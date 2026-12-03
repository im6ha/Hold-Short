import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/features/settings/data/settings_repository.dart';

part 'onboarding_state.dart';

/// Tracks the disclaimer acknowledgement and completes onboarding.
class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._settings) : super(const OnboardingState());

  final SettingsRepository _settings;

  void toggleAcknowledged() {
    emit(state.copyWith(acknowledged: !state.acknowledged));
  }

  Future<void> complete() async {
    if (!state.acknowledged || state.completed) return;
    await _settings.completeOnboarding();
    if (isClosed) return;
    emit(state.copyWith(completed: true));
  }
}
