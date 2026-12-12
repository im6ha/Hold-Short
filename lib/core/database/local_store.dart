import 'package:shared_preferences/shared_preferences.dart';

/// Tiny key/value wrapper around [SharedPreferences] for lightweight settings
/// such as theme and onboarding state. Incident content and replay progress
/// are persisted separately in the local SQLite database.
class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStore> open() async {
    return LocalStore(await SharedPreferences.getInstance());
  }

  bool getBool(String key, {bool defaultValue = false}) {
    return _prefs.getBool(key) ?? defaultValue;
  }

  Future<void> setBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  String? getString(String key) => _prefs.getString(key);

  Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }
}
