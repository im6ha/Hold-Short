import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart' show Locale, ThemeMode;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/services/feedback_service.dart';
import 'package:hold_short/features/settings/data/settings_repository.dart';
import 'package:hold_short/l10n/app_strings.dart';

part 'settings_state.dart';

/// App-wide preferences: theme, sound effects, haptic feedback.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(SettingsRepository repository, FeedbackService feedback)
      : _repository = repository,
        _feedback = feedback,
        super(
          SettingsState(
            themeMode: repository.readThemeMode(),
            locale: repository.readLocale(),
            soundEnabled: repository.readSoundEnabled(),
            hapticEnabled: repository.readHapticEnabled(),
          ),
        ) {
    AppStrings.setLocale(state.locale);
    _applyFeedbackSettings();
  }

  final SettingsRepository _repository;
  final FeedbackService _feedback;

  void setThemeMode(ThemeMode mode) {
    if (mode == state.themeMode) return;
    emit(state.copyWith(themeMode: mode));
    _repository.writeThemeMode(mode);
  }

  Future<void> setLocale(Locale locale) async {
    final normalized = locale.languageCode == 'fr' ? const Locale('fr') : const Locale('en');
    if (normalized == state.locale) return;
    AppStrings.setLocale(normalized);
    emit(state.copyWith(locale: normalized));
    await _repository.writeLocale(normalized);
  }

  void setSoundEnabled(bool value) {
    emit(state.copyWith(soundEnabled: value));
    _repository.writeSoundEnabled(value);
    _applyFeedbackSettings();
    _feedback.selection();
  }

  void setHapticEnabled(bool value) {
    emit(state.copyWith(hapticEnabled: value));
    _repository.writeHapticEnabled(value);
    _applyFeedbackSettings();
    _feedback.selection();
  }

  void _applyFeedbackSettings() {
    _feedback.configure(sound: state.soundEnabled, haptics: state.hapticEnabled);
  }
}
