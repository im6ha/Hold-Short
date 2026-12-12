part of 'register_cubit.dart';

enum RegisterStatus { editing, submitting }

class RegisterState extends Equatable {
  const RegisterState({
    this.nickname = '',
    this.email = '',
    this.password = '',
    this.confirmPassword = '',
    this.nicknameError,
    this.emailError,
    this.passwordError,
    this.confirmError,
    this.formError,
    this.status = RegisterStatus.editing,
  });

  final String nickname;
  final String email;
  final String password;
  final String confirmPassword;
  final String? nicknameError;
  final String? emailError;
  final String? passwordError;
  final String? confirmError;
  final String? formError;
  final RegisterStatus status;

  bool get isSubmitting => status == RegisterStatus.submitting;

  RegisterState copyWith({
    String? nickname,
    String? email,
    String? password,
    String? confirmPassword,
    bool clearNicknameError = false,
    bool clearEmailError = false,
    bool clearPasswordError = false,
    bool clearConfirmError = false,
    bool clearFormError = false,
    RegisterStatus? status,
  }) {
    return RegisterState(
      nickname: nickname ?? this.nickname,
      email: email ?? this.email,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      nicknameError: clearNicknameError ? null : nicknameError,
      emailError: clearEmailError ? null : emailError,
      passwordError: clearPasswordError ? null : passwordError,
      confirmError: clearConfirmError ? null : confirmError,
      formError: clearFormError ? null : formError,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
        nickname,
        email,
        password,
        confirmPassword,
        nicknameError,
        emailError,
        passwordError,
        confirmError,
        formError,
        status,
      ];
}
