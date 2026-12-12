import 'package:flutter_test/flutter_test.dart';
import 'package:hold_short/core/database/session_store.dart';
import 'package:hold_short/core/services/api_client.dart';
import 'package:hold_short/core/services/google_id_token_provider.dart';
import 'package:hold_short/features/auth/data/auth_repository.dart';
import 'package:hold_short/features/auth/logic/auth_cubit.dart';
import 'package:hold_short/features/auth/logic/auth_validators.dart';
import 'package:hold_short/features/auth/logic/google_sign_in_cubit.dart';
import 'package:hold_short/features/auth/logic/login_cubit.dart';
import 'package:hold_short/features/auth/logic/register_cubit.dart';
import 'package:hold_short/l10n/app_strings.dart';

import 'helpers/fake_auth_backend.dart';

void main() {
  late FakeAuthBackend backend;
  late FakeGoogleIdTokenProvider google;
  late AuthRepository repository;

  setUp(() {
    backend = FakeAuthBackend();
    google = FakeGoogleIdTokenProvider();
    repository = AuthRepository(
      api: ApiClient(baseUrl: 'http://test', httpClient: backend.client),
      store: MemorySessionStore(),
      google: google,
    );
  });

  tearDown(() => repository.dispose());

  group('AuthValidators', () {
    test('email', () {
      expect(AuthValidators.email(''), AppStrings.emailRequired);
      expect(AuthValidators.email('nope'), AppStrings.emailInvalid);
      expect(AuthValidators.email(' a@b.co '), isNull);
    });

    test('new password length', () {
      expect(AuthValidators.newPassword(''), AppStrings.passwordRequired);
      expect(AuthValidators.newPassword('short'), isNotNull);
      expect(AuthValidators.newPassword('long enough'), isNull);
    });

    test('nickname length is trimmed and bounded, uniqueness is not required', () {
      expect(AuthValidators.nickname('  '), AppStrings.nicknameRequired);
      expect(AuthValidators.nickname('x'), isNotNull);
      expect(AuthValidators.nickname('y' * 31), isNotNull);
      expect(AuthValidators.nickname('Maverick'), isNull);
    });

    test('confirm password', () {
      expect(AuthValidators.confirmPassword('abc12345', ''), isNotNull);
      expect(AuthValidators.confirmPassword('abc12345', 'abc12346'), AppStrings.passwordsDoNotMatch);
      expect(AuthValidators.confirmPassword('abc12345', 'abc12345'), isNull);
    });
  });

  group('LoginCubit', () {
    test('invalid input is rejected without calling the server', () async {
      final cubit = LoginCubit(repository);
      await cubit.submit();

      expect(cubit.state.emailError, AppStrings.emailRequired);
      expect(cubit.state.passwordError, AppStrings.passwordRequired);
      expect(backend.requests, isEmpty);
      await cubit.close();
    });

    test('wrong credentials show a form error and keep the typed values', () async {
      backend.addUser(email: 'a@example.com', nickname: 'A', password: 'password1');
      final cubit = LoginCubit(repository)
        ..emailChanged('a@example.com')
        ..passwordChanged('wrong-password');

      await cubit.submit();

      expect(cubit.state.formError, 'Incorrect email or password.');
      expect(cubit.state.isSubmitting, isFalse);
      expect(cubit.state.email, 'a@example.com');
      await cubit.close();
    });

    test('network errors are explained', () async {
      backend.offline = true;
      final cubit = LoginCubit(repository)
        ..emailChanged('a@example.com')
        ..passwordChanged('password1');

      await cubit.submit();

      expect(cubit.state.formError, contains('Cannot reach the server'));
      await cubit.close();
    });

    test('typing clears the errors', () async {
      final cubit = LoginCubit(repository);
      await cubit.submit();
      expect(cubit.state.emailError, isNotNull);

      cubit.emailChanged('a');
      expect(cubit.state.emailError, isNull);
      await cubit.close();
    });

    test('successful login authenticates the AuthCubit', () async {
      backend.addUser(email: 'a@example.com', nickname: 'Ace', password: 'password1');
      final auth = AuthCubit(repository);
      final cubit = LoginCubit(repository)
        ..emailChanged('a@example.com')
        ..passwordChanged('password1');

      await cubit.submit();
      await Future<void>.delayed(Duration.zero);

      expect(auth.state.status, AuthStatus.authenticated);
      expect(auth.state.user?.nickname, 'Ace');
      await cubit.close();
      await auth.close();
    });
  });

  group('RegisterCubit', () {
    RegisterCubit filled({
      String nickname = 'Maverick',
      String email = 'pilot@example.com',
      String password = 'password1',
      String confirm = 'password1',
    }) {
      return RegisterCubit(repository)
        ..nicknameChanged(nickname)
        ..emailChanged(email)
        ..passwordChanged(password)
        ..confirmPasswordChanged(confirm);
    }

    test('every field is validated before sending', () async {
      final cubit = filled(nickname: '', email: 'bad', password: 'short', confirm: 'other');
      await cubit.submit();

      expect(cubit.state.nicknameError, isNotNull);
      expect(cubit.state.emailError, isNotNull);
      expect(cubit.state.passwordError, isNotNull);
      expect(cubit.state.confirmError, isNotNull);
      expect(backend.requests, isEmpty);
      await cubit.close();
    });

    test('mismatching passwords are caught on the device', () async {
      final cubit = filled(confirm: 'password2');
      await cubit.submit();

      expect(cubit.state.confirmError, AppStrings.passwordsDoNotMatch);
      expect(backend.requests, isEmpty);
      await cubit.close();
    });

    test('an already registered email is shown under the email field', () async {
      backend.addUser(email: 'pilot@example.com', nickname: 'Other', password: 'password1');
      final cubit = filled();

      await cubit.submit();

      expect(cubit.state.emailError, 'An account with this email already exists.');
      expect(cubit.state.formError, isNull);
      await cubit.close();
    });

    test('a nickname that is already used is accepted', () async {
      backend.addUser(email: 'first@example.com', nickname: 'Maverick', password: 'password1');
      final auth = AuthCubit(repository);
      final cubit = filled(nickname: 'Maverick', email: 'second@example.com');

      await cubit.submit();
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.nicknameError, isNull);
      expect(auth.state.status, AuthStatus.authenticated);
      await cubit.close();
      await auth.close();
    });
  });

  group('AuthCubit', () {
    test('restoreSession without a saved token ends up signed out', () async {
      final auth = AuthCubit(repository);
      expect(auth.state.status, AuthStatus.unknown);

      await auth.restoreSession();

      expect(auth.state.status, AuthStatus.unauthenticated);
      await auth.close();
    });

    test('signOut returns to the unauthenticated state', () async {
      backend.addUser(email: 'a@example.com', nickname: 'A', password: 'password1');
      final auth = AuthCubit(repository);
      await repository.login(email: 'a@example.com', password: 'password1');
      await Future<void>.delayed(Duration.zero);
      expect(auth.state.isAuthenticated, isTrue);

      await auth.signOut();
      await Future<void>.delayed(Duration.zero);

      expect(auth.state.status, AuthStatus.unauthenticated);
      await auth.close();
    });
  });

  group('GoogleSignInCubit', () {
    const account = FakeGoogleAccount(subject: 'g-1', email: 'ann@gmail.com', name: 'Ann');

    test('is available only when the provider is configured', () async {
      final disabled = AuthRepository(
        api: ApiClient(baseUrl: 'http://test', httpClient: backend.client),
        store: MemorySessionStore(),
        google: FakeGoogleIdTokenProvider(isAvailable: false),
      );
      expect(GoogleSignInCubit(repository).isAvailable, isTrue);
      expect(GoogleSignInCubit(disabled).isAvailable, isFalse);
      disabled.dispose();
    });

    test('a successful sign-in authenticates the AuthCubit', () async {
      backend.googleAccounts['good'] = account;
      google.nextToken = 'good';
      final auth = AuthCubit(repository);
      final cubit = GoogleSignInCubit(repository);

      await cubit.signIn();
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.isSubmitting, isFalse);
      expect(cubit.state.errorMessage, isNull);
      expect(auth.state.status, AuthStatus.authenticated);
      expect(auth.state.user?.nickname, 'Ann');
      await cubit.close();
      await auth.close();
    });

    test('cancelling shows no error', () async {
      google.nextToken = null;
      final cubit = GoogleSignInCubit(repository);

      await cubit.signIn();

      expect(cubit.state.errorMessage, isNull);
      expect(cubit.state.isSubmitting, isFalse);
      await cubit.close();
    });

    test('SDK failures and server rejections become messages', () async {
      final cubit = GoogleSignInCubit(repository);

      google.error = const GoogleSignInFailure('No connection.');
      await cubit.signIn();
      expect(cubit.state.errorMessage, 'No connection.');

      google.error = null;
      google.nextToken = 'forged';
      await cubit.signIn();
      expect(cubit.state.errorMessage, 'Google sign-in failed. Please try again.');

      backend.addUser(email: 'ann@gmail.com', nickname: 'Ann', password: 'password1');
      backend.googleAccounts['good'] = account;
      google.nextToken = 'good';
      await cubit.signIn();
      expect(cubit.state.errorMessage, contains('already exists'));
      await cubit.close();
    });

    test('a second tap while signing in is ignored', () async {
      backend.googleAccounts['good'] = account;
      google.nextToken = 'good';
      final cubit = GoogleSignInCubit(repository);

      await Future.wait([cubit.signIn(), cubit.signIn()]);

      expect(google.getTokenCalls, 1);
      await cubit.close();
    });
  });
}
