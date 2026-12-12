import 'package:flutter/material.dart' show Locale, ThemeMode;
import 'package:hold_short/core/database/local_store.dart';

/// Persists user preferences and the "onboarding completed" flag.
class SettingsRepository {
  SettingsRepository(this._store);

  static const String _themeKey = 'settings.theme_mode';
  static const String _localeKey = 'settings.locale';
  static const String _soundKey = 'settings.sound_enabled';
  static const String _hapticKey = 'settings.haptic_enabled';
  static const String _onboardingKey = 'onboarding.completed';

  final LocalStore _store;

  ThemeMode readThemeMode() {
    final saved = _store.getString(_themeKey);
    for (final mode in ThemeMode.values) {
      if (mode.name == saved) return mode;
    }
    return ThemeMode.dark;
  }

  Future<void> writeThemeMode(ThemeMode mode) => _store.setString(_themeKey, mode.name);

  Locale readLocale() {
    final languageCode = _store.getString(_localeKey);
    return languageCode == 'fr' ? const Locale('fr') : const Locale('en');
  }

  Future<void> writeLocale(Locale locale) =>
      _store.setString(_localeKey, locale.languageCode == 'fr' ? 'fr' : 'en');

  bool readSoundEnabled() => _store.getBool(_soundKey, defaultValue: true);

  Future<void> writeSoundEnabled(bool value) => _store.setBool(_soundKey, value);

  bool readHapticEnabled() => _store.getBool(_hapticKey, defaultValue: true);

  Future<void> writeHapticEnabled(bool value) => _store.setBool(_hapticKey, value);

  bool get isOnboardingComplete => _store.getBool(_onboardingKey);

  Future<void> completeOnboarding() => _store.setBool(_onboardingKey, true);
}
