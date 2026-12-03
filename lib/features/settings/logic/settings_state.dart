part of 'settings_cubit.dart';

class SettingsState extends Equatable {
  const SettingsState({
    this.themeMode = ThemeMode.dark,
    this.soundEnabled = true,
    this.hapticEnabled = true,
  });

  final ThemeMode themeMode;
  final bool soundEnabled;
  final bool hapticEnabled;

  SettingsState copyWith({ThemeMode? themeMode, bool? soundEnabled, bool? hapticEnabled}) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticEnabled: hapticEnabled ?? this.hapticEnabled,
    );
  }

  @override
  List<Object?> get props => [themeMode, soundEnabled, hapticEnabled];
}
