import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/services/feedback_service.dart';
import 'package:hold_short/features/settings/data/settings_repository.dart';

part 'settings_state.dart';

/// App-wide preferences: theme, sound effects, haptic feedback.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(SettingsRepository repository, FeedbackService feedback)
      : _repository = repository,
        _feedback = feedback,
        super(
          SettingsState(
            themeMode: repository.readThemeMode(),
            soundEnabled: repository.readSoundEnabled(),
            hapticEnabled: repository.readHapticEnabled(),
          ),
        ) {
    _applyFeedbackSettings();
  }

  final SettingsRepository _repository;
  final FeedbackService _feedback;

  void setThemeMode(ThemeMode mode) {
    if (mode == state.themeMode) return;
    emit(state.copyWith(themeMode: mode));
    _repository.writeThemeMode(mode);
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
