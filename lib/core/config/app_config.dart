import 'package:flutter/foundation.dart';

/// Configuration for the whole app (dummy-data behaviour, simulated services).
class AppConfig {
  AppConfig._();

  // ---- Backend (Flask API) ----

  /// Override with `--dart-define=API_BASE_URL=https://api.example.com`.
  static const String _apiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');

  /// Base URL of the Flask API. By default the dev server on this computer:
  /// `10.0.2.2` is how the Android emulator reaches the host machine; the iOS
  /// simulator can use localhost. For a real phone pass `--dart-define`.
  static String get apiBaseUrl {
    if (_apiBaseUrlOverride.isNotEmpty) return _apiBaseUrlOverride;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }
    return 'http://127.0.0.1:5000';
  }

  /// OAuth **Web application** client id of your Google Cloud project. It is
  /// passed to the Google SDK as `serverClientId`, so the ID token that Google
  /// issues is addressed to it (`aud`), and the same value must be listed in the
  /// backend's `GOOGLE_CLIENT_IDS`. Without it the "Continue with Google"
  /// button is hidden.
  ///
  /// `flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=123-abc.apps.googleusercontent.com`
  static const String googleServerClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

  /// Give up on a request after this long (shows a "can't reach server" error).
  static const Duration apiTimeout = Duration(seconds: 12);

  // ---- Simulated services (learning content is still local dummy data) ----

  /// Simulated latency of the local "repositories".
  static const Duration simulatedLatency = Duration(milliseconds: 600);

  /// Simulated duration of the (fake) Google Play purchase flow.
  static const Duration purchaseLatency = Duration(milliseconds: 1400);

  /// The incident promoted on Home and in the Incident Library.
  static const String featuredIncidentId = 'ac143';

  /// Dummy price returned by the simulated billing service.
  static const String proPrice = r'$4.99';

  static const String contactEmail = 'feedback@holdshort.app';
}
