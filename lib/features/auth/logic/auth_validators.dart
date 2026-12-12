import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// Client-side checks. They mirror the backend rules (validation.py) so the
/// user gets instant feedback; the server remains the source of truth.
class AuthValidators {
  AuthValidators._();

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String value) {
    final email = value.trim();
    if (email.isEmpty) return AppStrings.emailRequired;
    if (email.length > AppConstants.emailMaxLength || !_emailPattern.hasMatch(email)) {
      return AppStrings.emailInvalid;
    }
    return null;
  }

  /// Rules for choosing a new password (registration).
  static String? newPassword(String value) {
    if (value.isEmpty) return AppStrings.passwordRequired;
    if (value.length < AppConstants.passwordMinLength) {
      return AppStrings.passwordTooShort(AppConstants.passwordMinLength);
    }
    if (value.length > AppConstants.passwordMaxLength) {
      return AppStrings.passwordTooLong(AppConstants.passwordMaxLength);
    }
    return null;
  }

  /// Login only requires a value; the server decides if it is correct.
  static String? existingPassword(String value) {
    return value.isEmpty ? AppStrings.passwordRequired : null;
  }

  static String? confirmPassword(String password, String confirmation) {
    if (confirmation.isEmpty) return AppStrings.confirmPasswordRequired;
    if (confirmation != password) return AppStrings.passwordsDoNotMatch;
    return null;
  }

  static String? nickname(String value) {
    final nickname = value.trim();
    if (nickname.isEmpty) return AppStrings.nicknameRequired;
    if (nickname.length < AppConstants.nicknameMinLength) {
      return AppStrings.nicknameTooShort(AppConstants.nicknameMinLength);
    }
    if (nickname.length > AppConstants.nicknameMaxLength) {
      return AppStrings.nicknameTooLong(AppConstants.nicknameMaxLength);
    }
    return null;
  }
}
