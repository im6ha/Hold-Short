import 'package:flutter_test/flutter_test.dart';
import 'package:hold_short/core/database/session_store.dart';
import 'package:hold_short/core/services/api_client.dart';
import 'package:hold_short/core/services/google_id_token_provider.dart';
import 'package:hold_short/features/auth/data/auth_repository.dart';

import 'helpers/fake_auth_backend.dart';

void main() {
  late FakeAuthBackend backend;
  late MemorySessionStore store;
  late FakeGoogleIdTokenProvider google;
  late ApiClient api;
  late DateTime now;
  late AuthRepository repository;

  setUp(() {
    backend = FakeAuthBackend();
    store = MemorySessionStore();
    google = FakeGoogleIdTokenProvider();
    api = ApiClient(baseUrl: 'http://test', httpClient: backend.client);
    now = DateTime(2030, 1, 1, 12);
    repository = AuthRepository(api: api, store: store, google: google, clock: () => now);
  });

  tearDown(() => repository.dispose());

  Future<Map<String, dynamic>> callMe() {
    return repository.withAccessToken((token) => api.get('/api/auth/me', token: token));
  }

  group('registration and login', () {
    test('register saves both tokens and announces the user', () async {
      final announced = <Object?>[];
      repository.userChanges.listen(announced.add);

      final user = await repository.register(
        nickname: ' Maverick ',
        email: 'Pilot@Example.com',
        password: 'correct horse',
      );
      await Future<void>.delayed(Duration.zero);

      expect(user.nickname, 'Maverick');
      expect(user.email, 'pilot@example.com');
      expect(user.providers, ['password']);
      final saved = await store.read();
      expect(saved?.accessToken, isNotEmpty);
      expect(saved?.refreshToken, isNotEmpty);
      expect(saved?.accessTokenExpiresAt, now.add(const Duration(seconds: 900)));
      expect(announced, [user]);
    });

    test('two users may share a nickname', () async {
      await repository.register(nickname: 'Maverick', email: 'a@example.com', password: 'password1');
      final second = await repository.register(
        nickname: 'Maverick',
        email: 'b@example.com',
        password: 'password1',
      );
      expect(second.nickname, 'Maverick');
    });

    test('a duplicate email is reported as a field error', () async {
      await repository.register(nickname: 'One', email: 'a@example.com', password: 'password1');

      await expectLater(
        repository.register(nickname: 'Two', email: 'A@example.com', password: 'password1'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.code, 'code', 'email_taken')
              .having((e) => e.fieldErrors['email'], 'email error', isNotNull),
        ),
      );
    });

    test('wrong credentials throw invalid_credentials and store nothing', () async {
      backend.addUser(email: 'a@example.com', nickname: 'A', password: 'password1');

      await expectLater(
        repository.login(email: 'a@example.com', password: 'wrong'),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'invalid_credentials')),
      );
      expect(await store.read(), isNull);
    });

    test('an unreachable server is reported as a network error', () async {
      backend.offline = true;

      await expectLater(
        repository.login(email: 'a@example.com', password: 'password1'),
        throwsA(isA<ApiException>().having((e) => e.isNetworkError, 'network', isTrue)),
      );
    });
  });

  group('restoreSession', () {
    test('without a saved session nothing is requested', () async {
      expect(await repository.restoreSession(), isNull);
      expect(backend.requests, isEmpty);
    });

    test('a valid session is restored without refreshing', () async {
      final id = backend.addUser(email: 'a@example.com', nickname: 'A', password: 'password1');
      await store.save(backend.storedSessionFor(id));

      final user = await repository.restoreSession();

      expect(user?.email, 'a@example.com');
      expect(backend.refreshCalls, 0);
    });

    test('an expired access token is refreshed first and the new pair is saved', () async {
      final id = backend.addUser(email: 'a@example.com', nickname: 'A', password: 'password1');
      final stale = backend.storedSessionFor(id, expiresAt: now.subtract(const Duration(minutes: 1)));
      await store.save(stale);

      final user = await repository.restoreSession();

      expect(user?.email, 'a@example.com');
      expect(backend.refreshCalls, 1);
      final saved = (await store.read())!;
      expect(saved.refreshToken, isNot(stale.refreshToken));
      expect(saved.accessToken, isNot(stale.accessToken));
      expect(saved.accessTokenExpiresAt.isAfter(now), isTrue);
    });

    test('a rejected refresh token signs the user out and clears the store', () async {
      final id = backend.addUser(email: 'a@example.com', nickname: 'A', password: 'password1');
      final session = backend.storedSessionFor(id, expiresAt: now.subtract(const Duration(minutes: 1)));
      await store.save(session);
      // The session was revoked on the server (e.g. signed out elsewhere).
      await api.post('/api/auth/logout', body: {'refresh_token': session.refreshToken});
      final announced = <Object?>[];
      repository.userChanges.listen(announced.add);

      expect(await repository.restoreSession(), isNull);
      await Future<void>.delayed(Duration.zero);

      expect(await store.read(), isNull);
      expect(announced, [null]);
    });

    test('while offline the saved user is kept', () async {
      final id = backend.addUser(email: 'a@example.com', nickname: 'Offline', password: 'password1');
      await store.save(backend.storedSessionFor(id));
      backend.offline = true;

      final user = await repository.restoreSession();

      expect(user?.nickname, 'Offline');
      expect(await store.read(), isNotNull);
    });

    test('offline with an expired access token the session survives too', () async {
      final id = backend.addUser(email: 'a@example.com', nickname: 'Offline', password: 'password1');
      await store.save(backend.storedSessionFor(id, expiresAt: now.subtract(const Duration(hours: 1))));
      backend.offline = true;

      expect((await repository.restoreSession())?.nickname, 'Offline');
      expect(await store.read(), isNotNull);
    });

    test('corrupt saved data is discarded', () async {
      await store.save(
        StoredSession(
          accessToken: 'a',
          refreshToken: 'r',
          accessTokenExpiresAt: now,
          user: const {'unexpected': true},
        ),
      );
      expect(await repository.restoreSession(), isNull);
      expect(await store.read(), isNull);
    });
  });

  group('automatic token refresh', () {
    setUp(() async {
      await repository.register(nickname: 'Pilot', email: 'a@example.com', password: 'password1');
    });

    test('a fresh access token is used as is', () async {
      await callMe();
      expect(backend.refreshCalls, 0);
    });

    test('a token about to expire is refreshed before the request', () async {
      now = now.add(const Duration(seconds: 900 - 10)); // inside the 30 s margin

      final response = await callMe();

      expect(response['user'], isNotNull);
      expect(backend.refreshCalls, 1);
    });

    test('parallel requests share ONE refresh (a refresh token works only once)', () async {
      now = now.add(const Duration(minutes: 20));

      final results = await Future.wait([callMe(), callMe(), callMe()]);

      expect(results, hasLength(3));
      expect(backend.refreshCalls, 1);
    });

    test('the rotated refresh token is persisted and used next time', () async {
      final before = (await store.read())!.refreshToken;
      now = now.add(const Duration(minutes: 20));
      await callMe();
      final afterFirst = (await store.read())!.refreshToken;
      expect(afterFirst, isNot(before));

      now = now.add(const Duration(minutes: 20));
      await callMe(); // would fail with "reused" if the old token were sent again
      expect(backend.refreshCalls, 2);
      expect(await store.read(), isNotNull);
    });

    test('server says token_expired (clock skew): refresh once and retry', () async {
      backend.expireAccessTokens();

      final response = await callMe();

      expect(response['user'], isNotNull);
      expect(backend.refreshCalls, 1);
    });

    test('when the refresh is rejected the user is signed out', () async {
      final session = (await store.read())!;
      await api.post('/api/auth/logout', body: {'refresh_token': session.refreshToken});
      now = now.add(const Duration(minutes: 20));
      final announced = <Object?>[];
      repository.userChanges.listen(announced.add);

      await expectLater(callMe(), throwsA(isA<ApiException>().having((e) => e.isUnauthorized, 'unauthorized', true)));
      await Future<void>.delayed(Duration.zero);

      expect(announced, [null]);
      expect(await store.read(), isNull);
      expect(repository.currentUser, isNull);
    });

    test('without a session requests fail fast', () async {
      await repository.signOut();
      await expectLater(callMe(), throwsA(isA<ApiException>()));
    });
  });

  group('signOut', () {
    test('clears the device, tells the server and signs out of Google', () async {
      await repository.register(nickname: 'Pilot', email: 'a@example.com', password: 'password1');
      final refreshToken = (await store.read())!.refreshToken;
      final announced = <Object?>[];
      repository.userChanges.listen(announced.add);

      await repository.signOut();
      await Future<void>.delayed(Duration.zero);

      expect(await store.read(), isNull);
      expect(announced, [null]);
      expect(google.signOutCalls, 1);
      expect(backend.requests.last, '/api/auth/logout');
      expect(backend.isRefreshTokenRevoked(refreshToken), isTrue);
    });

    test('works while offline', () async {
      await repository.register(nickname: 'Pilot', email: 'a@example.com', password: 'password1');
      backend.offline = true;

      await repository.signOut();

      expect(await store.read(), isNull);
      expect(repository.currentUser, isNull);
    });
  });

  group('Google (OpenID Connect)', () {
    const account = FakeGoogleAccount(subject: 'g-1', email: 'ann@gmail.com', name: 'Ann');

    test('first sign-in creates the account, second one reuses it', () async {
      backend.googleAccounts['token-1'] = account;
      google.nextToken = 'token-1';

      final first = await repository.signInWithGoogle();
      await repository.signOut();
      final second = await repository.signInWithGoogle();

      expect(first?.email, 'ann@gmail.com');
      expect(first?.usesGoogle, isTrue);
      expect(first?.providers, ['google']);
      expect(second?.id, first?.id);
      expect((await store.read())?.refreshToken, isNotEmpty);
    });

    test('the ID token is only forwarded to the backend', () async {
      backend.googleAccounts['token-1'] = account;
      google.nextToken = 'token-1';

      await repository.signInWithGoogle();

      expect(backend.requests, ['/api/auth/google']);
    });

    test('cancelling the account chooser is not an error and calls nothing', () async {
      google.nextToken = null;

      expect(await repository.signInWithGoogle(), isNull);
      expect(backend.requests, isEmpty);
      expect(await store.read(), isNull);
    });

    test('failures of the Google SDK are passed on', () async {
      google.error = const GoogleSignInFailure('boom');

      await expectLater(repository.signInWithGoogle(), throwsA(isA<GoogleSignInFailure>()));
    });

    test('a token the backend rejects is reported', () async {
      google.nextToken = 'forged';

      await expectLater(
        repository.signInWithGoogle(),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'invalid_google_token')),
      );
    });

    test('an e-mail that already has a password account is not taken over', () async {
      backend.addUser(email: 'ann@gmail.com', nickname: 'Ann', password: 'password1');
      backend.googleAccounts['token-1'] = account;
      google.nextToken = 'token-1';

      await expectLater(
        repository.signInWithGoogle(),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'email_in_use')),
      );
      expect(await store.read(), isNull);
    });
  });
}
