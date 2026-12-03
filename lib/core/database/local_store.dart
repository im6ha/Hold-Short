import 'package:shared_preferences/shared_preferences.dart';

/// Tiny key/value wrapper around [SharedPreferences]. It stores user
/// preferences only (theme, onboarding flag, Pro unlock). All learning
/// data comes from the in-memory dummy repositories.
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
