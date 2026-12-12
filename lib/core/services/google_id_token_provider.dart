import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hold_short/core/config/app_config.dart';

/// The Google sign-in itself failed (misconfiguration, no network, ...).
class GoogleSignInFailure implements Exception {
  const GoogleSignInFailure(this.message);

  final String message;

  @override
  String toString() => 'GoogleSignInFailure: $message';
}

/// Gets an OpenID Connect **ID token** from Google. The app never trusts it:
/// it only forwards it to the backend, which verifies it.
abstract class GoogleIdTokenProvider {
  /// False when no `GOOGLE_SERVER_CLIENT_ID` was configured (button hidden).
  bool get isAvailable;

  /// Opens Google's account chooser. Returns the ID token, or `null` when the
  /// user cancelled. Throws [GoogleSignInFailure] on errors.
  Future<String?> getIdToken();

  /// Forgets the Google account on this device.
  Future<void> signOut();
}

/// Real implementation using the native Google Sign-In SDK
/// (`google_sign_in`).
class PlatformGoogleIdTokenProvider implements GoogleIdTokenProvider {
  PlatformGoogleIdTokenProvider({String? serverClientId})
      : _serverClientId = serverClientId ?? AppConfig.googleServerClientId;

  final String _serverClientId;

  // Created lazily so apps without Google configured never touch the plugin.
  late final GoogleSignIn _google = GoogleSignIn(
    scopes: const ['email', 'profile'],
    serverClientId: _serverClientId.isEmpty ? null : _serverClientId,
  );

  @override
  bool get isAvailable => _serverClientId.isNotEmpty;

  @override
  Future<String?> getIdToken() async {
    try {
      // Drop any cached account so the account chooser is always shown and the
      // user can pick another Google account.
      await _google.signOut();
      final account = await _google.signIn();
      if (account == null) return null; // cancelled
      final authentication = await account.authentication;
      final idToken = authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const GoogleSignInFailure(
          'Google did not return an ID token. Check the Google client configuration.',
        );
      }
      return idToken;
    } on PlatformException catch (error) {
      if (error.code == 'sign_in_canceled') return null;
      if (error.code == 'network_error') {
        throw const GoogleSignInFailure('No connection. Check your network and try again.');
      }
      throw GoogleSignInFailure('Google sign-in failed (${error.code}).');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _google.signOut();
    } on Exception {
      // Nothing to do: the local session is cleared regardless.
    }
  }
}

/// Used when Google sign-in is not configured.
class DisabledGoogleIdTokenProvider implements GoogleIdTokenProvider {
  const DisabledGoogleIdTokenProvider();

  @override
  bool get isAvailable => false;

  @override
  Future<String?> getIdToken() async => null;

  @override
  Future<void> signOut() async {}
}
