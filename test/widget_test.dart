import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hold_short/core/database/local_store.dart';
import 'package:hold_short/core/database/session_store.dart';
import 'package:hold_short/features/settings/data/settings_repository.dart';
import 'package:hold_short/l10n/app_strings.dart';
import 'package:hold_short/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_auth_backend.dart';

/// Pumps the whole app against a fake backend on a phone-sized screen.
Future<void> pumpApp(
  WidgetTester tester, {
  required FakeAuthBackend backend,
  MemorySessionStore? sessions,
  FakeGoogleIdTokenProvider? google,
  bool onboardingDone = false,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final store = await LocalStore.open();
  if (onboardingDone) await SettingsRepository(store).completeOnboarding();

  await tester.pumpWidget(
    HoldShortApp(
      store: store,
      sessionStore: sessions ?? MemorySessionStore(),
      httpClient: backend.client,
      apiBaseUrl: 'http://test',
      googleProvider: google ?? FakeGoogleIdTokenProvider(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> fill(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.byKey(Key(key)), text);
}

void main() {
  testWidgets('first launch: onboarding -> register -> home -> tabs -> sign out', (tester) async {
    final backend = FakeAuthBackend();
    final sessions = MemorySessionStore();
    await pumpApp(tester, backend: backend, sessions: sessions);

    // UI-01 Onboarding gates "Get Started" behind the disclaimer.
    expect(find.text(AppStrings.onboardingHeadline), findsOneWidget);
    await tester.tap(find.text(AppStrings.acknowledgeDisclaimer));
    await tester.pump();
    await tester.tap(find.text(AppStrings.getStarted));
    await tester.pumpAndSettle();

    // Not signed in -> login screen.
    expect(find.text(AppStrings.loginSubtitle), findsOneWidget);

    // -> registration
    await tester.tap(find.text(AppStrings.createAccountLink));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.registerTitle), findsOneWidget);

    await fill(tester, 'register-nickname', 'Maverick');
    await fill(tester, 'register-email', 'pilot@example.com');
    await fill(tester, 'register-password', 'correct horse');
    await fill(tester, 'register-confirm', 'correct horse');
    await tester.ensureVisible(find.text(AppStrings.createAccount));
    await tester.tap(find.text(AppStrings.createAccount));
    await tester.pumpAndSettle();

    // UI-02 Home greets the user by nickname; the JWT pair was saved.
    expect(find.text(AppStrings.welcomeBackTo('Maverick')), findsOneWidget);
    expect(find.text('US Airways 1549'), findsOneWidget);
    final saved = await sessions.read();
    expect(saved?.accessToken, isNotEmpty);
    expect(saved?.refreshToken, isNotEmpty);

    // Bottom navigation: Incident Library, ATC Academy, Logbook.
    await tester.tap(find.text(AppStrings.navIncidents));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.librarySubtitle), findsOneWidget);
    expect(find.text('Qantas 32'), findsOneWidget);

    await tester.tap(find.text(AppStrings.navAcademy));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.academySubtitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.navLogbook));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.logbookSubtitle), findsOneWidget);

    // Settings -> Account -> Sign out -> back to login, session wiped.
    await tester.tap(find.text(AppStrings.navHome));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(AppStrings.settingsTooltip));
    await tester.pumpAndSettle();
    expect(find.text('pilot@example.com'), findsOneWidget);

    await tester.tap(find.text(AppStrings.signOut));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: find.text(AppStrings.signOut)),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.loginSubtitle), findsOneWidget);
    expect(await sessions.read(), isNull);
    expect(backend.requests, contains('/api/auth/logout'));
  });

  testWidgets('login shows an error for wrong credentials, then signs in', (tester) async {
    final backend = FakeAuthBackend()
      ..addUser(email: 'ace@example.com', nickname: 'Ace', password: 'password1');
    await pumpApp(tester, backend: backend, onboardingDone: true);

    expect(find.text(AppStrings.loginSubtitle), findsOneWidget);

    await fill(tester, 'login-email', 'ace@example.com');
    await fill(tester, 'login-password', 'wrong-password');
    await tester.tap(find.text(AppStrings.signIn));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect email or password.'), findsOneWidget);

    await fill(tester, 'login-password', 'password1');
    await tester.tap(find.text(AppStrings.signIn));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.welcomeBackTo('Ace')), findsOneWidget);
  });

  testWidgets('empty login form shows field errors and sends nothing', (tester) async {
    final backend = FakeAuthBackend();
    await pumpApp(tester, backend: backend, onboardingDone: true);

    await tester.tap(find.text(AppStrings.signIn));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.emailRequired), findsOneWidget);
    expect(find.text(AppStrings.passwordRequired), findsOneWidget);
    expect(backend.requests, isEmpty);
  });

  group('Continue with Google', () {
    const account = FakeGoogleAccount(subject: 'g-1', email: 'ann@gmail.com', name: 'Ann');

    testWidgets('creates an account and signs in on the Login screen', (tester) async {
      final backend = FakeAuthBackend()..googleAccounts['good-id-token'] = account;
      final google = FakeGoogleIdTokenProvider()..nextToken = 'good-id-token';
      final sessions = MemorySessionStore();
      await pumpApp(tester, backend: backend, sessions: sessions, google: google, onboardingDone: true);

      await tester.tap(find.text(AppStrings.continueWithGoogle));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.welcomeBackTo('Ann')), findsOneWidget);
      expect(google.getTokenCalls, 1);
      expect((await sessions.read())?.refreshToken, isNotEmpty);

      // The Account section says how this user signs in.
      await tester.tap(find.byTooltip(AppStrings.settingsTooltip));
      await tester.pumpAndSettle();
      expect(find.text('ann@gmail.com · ${AppStrings.signedInWithGoogle}'), findsOneWidget);
    });

    testWidgets('is offered on the Register screen too', (tester) async {
      final backend = FakeAuthBackend()..googleAccounts['good-id-token'] = account;
      final google = FakeGoogleIdTokenProvider()..nextToken = 'good-id-token';
      await pumpApp(tester, backend: backend, google: google, onboardingDone: true);

      await tester.tap(find.text(AppStrings.createAccountLink));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(AppStrings.continueWithGoogle));
      await tester.tap(find.text(AppStrings.continueWithGoogle));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.welcomeBackTo('Ann')), findsOneWidget);
    });

    testWidgets('cancelling the Google chooser leaves the screen unchanged', (tester) async {
      final backend = FakeAuthBackend();
      final google = FakeGoogleIdTokenProvider()..nextToken = null;
      await pumpApp(tester, backend: backend, google: google, onboardingDone: true);

      await tester.tap(find.text(AppStrings.continueWithGoogle));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.loginSubtitle), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsNothing);
      expect(backend.requests, isEmpty);
    });

    testWidgets('an e-mail that already has a password account shows the server message', (tester) async {
      final backend = FakeAuthBackend()
        ..addUser(email: 'ann@gmail.com', nickname: 'Ann', password: 'password1')
        ..googleAccounts['good-id-token'] = account;
      final google = FakeGoogleIdTokenProvider()..nextToken = 'good-id-token';
      await pumpApp(tester, backend: backend, google: google, onboardingDone: true);

      await tester.tap(find.text(AppStrings.continueWithGoogle));
      await tester.pumpAndSettle();

      expect(find.textContaining('already exists'), findsOneWidget);
      expect(find.text(AppStrings.loginSubtitle), findsOneWidget);
    });

    testWidgets('the button is hidden when Google sign-in is not configured', (tester) async {
      await pumpApp(
        tester,
        backend: FakeAuthBackend(),
        google: FakeGoogleIdTokenProvider(isAvailable: false),
        onboardingDone: true,
      );

      expect(find.text(AppStrings.continueWithGoogle), findsNothing);
      expect(find.text(AppStrings.signIn), findsOneWidget);
    });
  });

  group('saved sessions', () {
    testWidgets('a saved session skips the login screen', (tester) async {
      final backend = FakeAuthBackend();
      final id = backend.addUser(email: 'ace@example.com', nickname: 'Ace', password: 'password1');
      final sessions = MemorySessionStore()..save(backend.storedSessionFor(id));

      await pumpApp(tester, backend: backend, sessions: sessions, onboardingDone: true);

      expect(find.text(AppStrings.welcomeBackTo('Ace')), findsOneWidget);
      expect(find.text(AppStrings.loginSubtitle), findsNothing);
      expect(backend.refreshCalls, 0);
    });

    testWidgets('an expired access token is refreshed silently at launch', (tester) async {
      final backend = FakeAuthBackend();
      final id = backend.addUser(email: 'ace@example.com', nickname: 'Ace', password: 'password1');
      final stale = backend.storedSessionFor(
        id,
        expiresAt: DateTime.now().subtract(const Duration(hours: 2)),
      );
      final sessions = MemorySessionStore()..save(stale);

      await pumpApp(tester, backend: backend, sessions: sessions, onboardingDone: true);

      expect(find.text(AppStrings.welcomeBackTo('Ace')), findsOneWidget);
      expect(backend.refreshCalls, 1);
      expect((await sessions.read())?.refreshToken, isNot(stale.refreshToken));
    });

    testWidgets('a session the server has revoked ends at the login screen', (tester) async {
      final backend = FakeAuthBackend();
      final id = backend.addUser(email: 'ace@example.com', nickname: 'Ace', password: 'password1');
      final revoked = backend.storedSessionFor(
        id,
        expiresAt: DateTime.now().subtract(const Duration(hours: 2)),
      );
      final sessions = MemorySessionStore()..save(revoked);
      // e.g. signed out on another device
      await backend.client.post(
        Uri.parse('http://test/api/auth/logout'),
        headers: {'Content-Type': 'application/json'},
        body: '{"refresh_token": "${revoked.refreshToken}"}',
      );

      await pumpApp(tester, backend: backend, sessions: sessions, onboardingDone: true);

      expect(find.text(AppStrings.loginSubtitle), findsOneWidget);
      expect(await sessions.read(), isNull);
    });

    testWidgets('offline start keeps the saved user signed in', (tester) async {
      final backend = FakeAuthBackend();
      final id = backend.addUser(email: 'ace@example.com', nickname: 'Ace', password: 'password1');
      final sessions = MemorySessionStore()..save(backend.storedSessionFor(id));
      backend.offline = true;

      await pumpApp(tester, backend: backend, sessions: sessions, onboardingDone: true);

      expect(find.text(AppStrings.welcomeBackTo('Ace')), findsOneWidget);
    });
  });
}
