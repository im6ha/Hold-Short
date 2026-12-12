import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/services/api_client.dart';
import 'package:hold_short/features/auth/data/auth_repository.dart';
import 'package:hold_short/features/auth/logic/auth_validators.dart';
import 'package:hold_short/l10n/app_strings.dart';

part 'login_state.dart';

/// Login form: validation, submission and error mapping.
/// On success the repository announces the user and [AuthCubit] / the router
/// take over, so there is nothing to navigate here.
class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._repository) : super(const LoginState());

  final AuthRepository _repository;

  void emailChanged(String value) {
    emit(state.copyWith(email: value, clearEmailError: true, clearFormError: true));
  }

  void passwordChanged(String value) {
    emit(state.copyWith(password: value, clearPasswordError: true, clearFormError: true));
  }

  Future<void> submit() async {
    if (state.isSubmitting) return;

    final emailError = AuthValidators.email(state.email);
    final passwordError = AuthValidators.existingPassword(state.password);
    if (emailError != null || passwordError != null) {
      emit(
        LoginState(
          email: state.email,
          password: state.password,
          emailError: emailError,
          passwordError: passwordError,
        ),
      );
      return;
    }

    emit(state.copyWith(status: LoginStatus.submitting, clearFormError: true));
    try {
      await _repository.login(email: state.email, password: state.password);
      if (!isClosed) emit(state.copyWith(status: LoginStatus.editing));
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        LoginState(
          email: state.email,
          password: state.password,
          emailError: error.fieldErrors['email'],
          passwordError: error.fieldErrors['password'],
          formError: error.fieldErrors.isEmpty ? error.message : null,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        LoginState(
          email: state.email,
          password: state.password,
          formError: AppStrings.errorGeneric,
        ),
      );
    }
  }
}
