part of 'login_cubit.dart';

enum LoginStatus { editing, submitting }

class LoginState extends Equatable {
  const LoginState({
    this.email = '',
    this.password = '',
    this.emailError,
    this.passwordError,
    this.formError,
    this.status = LoginStatus.editing,
  });

  final String email;
  final String password;
  final String? emailError;
  final String? passwordError;

  /// Error not tied to one field (wrong credentials, no connection...).
  final String? formError;
  final LoginStatus status;

  bool get isSubmitting => status == LoginStatus.submitting;

  LoginState copyWith({
    String? email,
    String? password,
    bool clearEmailError = false,
    bool clearPasswordError = false,
    bool clearFormError = false,
    LoginStatus? status,
  }) {
    return LoginState(
      email: email ?? this.email,
      password: password ?? this.password,
      emailError: clearEmailError ? null : emailError,
      passwordError: clearPasswordError ? null : passwordError,
      formError: clearFormError ? null : formError,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [email, password, emailError, passwordError, formError, status];
}
