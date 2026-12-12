part of 'settings_cubit.dart';

class SettingsState extends Equatable {
  const SettingsState({
    this.themeMode = ThemeMode.dark,
    this.locale = const Locale('en'),
    this.soundEnabled = true,
    this.hapticEnabled = true,
  });

  final ThemeMode themeMode;
  final Locale locale;
  final bool soundEnabled;
  final bool hapticEnabled;

  SettingsState copyWith({ThemeMode? themeMode, Locale? locale, bool? soundEnabled, bool? hapticEnabled}) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticEnabled: hapticEnabled ?? this.hapticEnabled,
    );
  }

  @override
  List<Object?> get props => [themeMode, locale, soundEnabled, hapticEnabled];
}
