import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/services/api_client.dart';
import 'package:hold_short/core/services/google_id_token_provider.dart';
import 'package:hold_short/features/auth/data/auth_repository.dart';
import 'package:hold_short/l10n/app_strings.dart';

part 'google_sign_in_state.dart';

/// "Continue with Google" on the Login and Register screens. The same button
/// does both: the backend creates the account on first use.
class GoogleSignInCubit extends Cubit<GoogleSignInState> {
  GoogleSignInCubit(this._repository) : super(const GoogleSignInState());

  final AuthRepository _repository;

  /// False when no Google client id is configured (the button is hidden).
  bool get isAvailable => _repository.isGoogleSignInAvailable;

  Future<void> signIn() async {
    if (state.isSubmitting) return;
    emit(const GoogleSignInState(status: GoogleSignInStatus.submitting));
    try {
      // `null` = the user closed the account chooser: not an error.
      await _repository.signInWithGoogle();
      if (!isClosed) emit(const GoogleSignInState());
    } on GoogleSignInFailure catch (error) {
      if (!isClosed) emit(GoogleSignInState(errorMessage: error.message));
    } on ApiException catch (error) {
      if (!isClosed) emit(GoogleSignInState(errorMessage: error.message));
    } catch (_) {
      if (!isClosed) emit(GoogleSignInState(errorMessage: AppStrings.googleFailed));
    }
  }
}
