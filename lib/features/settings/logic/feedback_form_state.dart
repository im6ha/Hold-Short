part of 'feedback_form_cubit.dart';

enum FeedbackStatus { editing, submitting, success }

class FeedbackFormState extends Equatable {
  const FeedbackFormState({
    this.email = '',
    this.message = '',
    this.emailError,
    this.messageError,
    this.status = FeedbackStatus.editing,
  });

  final String email;
  final String message;
  final String? emailError;
  final String? messageError;
  final FeedbackStatus status;

  bool get isSubmitting => status == FeedbackStatus.submitting;

  FeedbackFormState copyWith({
    String? email,
    String? message,
    bool clearEmailError = false,
    bool clearMessageError = false,
    FeedbackStatus? status,
  }) {
    return FeedbackFormState(
      email: email ?? this.email,
      message: message ?? this.message,
      emailError: clearEmailError ? null : emailError,
      messageError: clearMessageError ? null : messageError,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [email, message, emailError, messageError, status];
}
