part of 'google_sign_in_cubit.dart';

enum GoogleSignInStatus { idle, submitting }

class GoogleSignInState extends Equatable {
  const GoogleSignInState({this.status = GoogleSignInStatus.idle, this.errorMessage});

  final GoogleSignInStatus status;
  final String? errorMessage;

  bool get isSubmitting => status == GoogleSignInStatus.submitting;

  @override
  List<Object?> get props => [status, errorMessage];
}
