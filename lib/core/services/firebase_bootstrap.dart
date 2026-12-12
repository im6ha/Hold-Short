import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Initializes Firebase from the native Android/iOS Firebase configuration
/// created by `flutterfire configure`. Builds without Firebase platform files
/// continue to run, with analytics and push features safely disabled.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool get isInitialized => Firebase.apps.isNotEmpty;

  static Future<bool> initialize() async {
    if (isInitialized) return true;
    try {
      await Firebase.initializeApp();
      return true;
    } on Exception catch (error) {
      debugPrint('Firebase initialization skipped: $error');
      return false;
    }
  }
}
