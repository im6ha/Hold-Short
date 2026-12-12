import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';

/// Thin wrapper around Firebase Analytics. It intentionally becomes a no-op
/// when Firebase has not been configured (for example in widget tests or a
/// local build before Firebase project setup).
class AnalyticsService {
  const AnalyticsService();

  FirebaseAnalytics? get _analytics => Firebase.apps.isEmpty ? null : FirebaseAnalytics.instance;

  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    final analytics = _analytics;
    if (analytics == null) return;
    try {
      await analytics.logEvent(name: name, parameters: parameters);
    } on Exception {
      // Analytics must never prevent learning flows from completing.
    }
  }

  Future<void> setUserId(String? userId) async {
    final analytics = _analytics;
    if (analytics == null) return;
    try {
      await analytics.setUserId(id: userId);
    } on Exception {
      // Analytics is best-effort and non-critical.
    }
  }

  Future<void> setUserProperty(String name, String? value) async {
    final analytics = _analytics;
    if (analytics == null) return;
    try {
      await analytics.setUserProperty(name: name, value: value);
    } on Exception {
      // Analytics is best-effort and non-critical.
    }
  }
}
