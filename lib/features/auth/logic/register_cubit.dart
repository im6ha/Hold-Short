import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/services/api_client.dart';
import 'package:hold_short/features/auth/data/auth_repository.dart';
import 'package:hold_short/features/auth/logic/auth_validators.dart';
import 'package:hold_short/l10n/app_strings.dart';

part 'register_state.dart';

/// Registration form: validation, submission and server error mapping
/// (e.g. "email already registered" is shown under the e-mail field).
class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._repository) : super(const RegisterState());

  final AuthRepository _repository;

  void nicknameChanged(String value) {
    emit(state.copyWith(nickname: value, clearNicknameError: true, clearFormError: true));
  }

  void emailChanged(String value) {
    emit(state.copyWith(email: value, clearEmailError: true, clearFormError: true));
  }

  void passwordChanged(String value) {
    emit(
      state.copyWith(
        password: value,
        clearPasswordError: true,
        clearConfirmError: true,
        clearFormError: true,
      ),
    );
  }

  void confirmPasswordChanged(String value) {
    emit(state.copyWith(confirmPassword: value, clearConfirmError: true, clearFormError: true));
  }

  Future<void> submit() async {
    if (state.isSubmitting) return;

    final nicknameError = AuthValidators.nickname(state.nickname);
    final emailError = AuthValidators.email(state.email);
    final passwordError = AuthValidators.newPassword(state.password);
    final confirmError = AuthValidators.confirmPassword(state.password, state.confirmPassword);

    if (nicknameError != null ||
        emailError != null ||
        passwordError != null ||
        confirmError != null) {
      emit(
        RegisterState(
          nickname: state.nickname,
          email: state.email,
          password: state.password,
          confirmPassword: state.confirmPassword,
          nicknameError: nicknameError,
          emailError: emailError,
          passwordError: passwordError,
          confirmError: confirmError,
        ),
      );
      return;
    }

    emit(state.copyWith(status: RegisterStatus.submitting, clearFormError: true));
    try {
      await _repository.register(
        nickname: state.nickname,
        email: state.email,
        password: state.password,
      );
      if (!isClosed) emit(state.copyWith(status: RegisterStatus.editing));
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        RegisterState(
          nickname: state.nickname,
          email: state.email,
          password: state.password,
          confirmPassword: state.confirmPassword,
          nicknameError: error.fieldErrors['nickname'],
          emailError: error.fieldErrors['email'],
          passwordError: error.fieldErrors['password'],
          formError: error.fieldErrors.isEmpty ? error.message : null,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        RegisterState(
          nickname: state.nickname,
          email: state.email,
          password: state.password,
          confirmPassword: state.confirmPassword,
          formError: AppStrings.errorGeneric,
        ),
      );
    }
  }
}
