import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/config/app_config.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/l10n/app_strings.dart';

part 'feedback_form_state.dart';

/// Form state + validation for "Contact & Feedback". Sending is simulated.
class FeedbackFormCubit extends Cubit<FeedbackFormState> {
  FeedbackFormCubit({this.latency = AppConfig.simulatedLatency})
      : super(const FeedbackFormState());

  final Duration latency;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  void emailChanged(String value) {
    emit(state.copyWith(email: value, clearEmailError: true));
  }

  void messageChanged(String value) {
    emit(state.copyWith(message: value, clearMessageError: true));
  }

  Future<void> submit() async {
    if (state.status == FeedbackStatus.submitting) return;

    final email = state.email.trim();
    final message = state.message.trim();
    final emailError =
        email.isNotEmpty && !_emailPattern.hasMatch(email) ? AppStrings.emailInvalid : null;
    final messageError =
        message.length < AppConstants.minFeedbackLength ? AppStrings.messageTooShort : null;

    if (emailError != null || messageError != null) {
      emit(FeedbackFormState(
        email: state.email,
        message: state.message,
        emailError: emailError,
        messageError: messageError,
      ));
      return;
    }

    emit(state.copyWith(status: FeedbackStatus.submitting));
    await Future<void>.delayed(latency);
    if (isClosed) return;
    emit(state.copyWith(status: FeedbackStatus.success));
  }
}
