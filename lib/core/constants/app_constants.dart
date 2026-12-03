/// Truly immutable, app-wide static values.
class AppConstants {
  AppConstants._();

  static const String appName = 'Hold Short';
  static const String appVersion = '1.0.0';
  static const String fontFamily = 'Inter';
  static const int minFeedbackLength = 10;
}

class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Horizontal padding used by every screen.
  static const double screen = 24;
}

class AppRadius {
  AppRadius._();

  static const double tile = 12;
  static const double button = 14;
  static const double card = 16;
  static const double sheet = 24;
  static const double pill = 999;
}
