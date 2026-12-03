import 'package:flutter/services.dart';

/// Plays haptic / sound feedback for interactions, honouring the
/// "Sound Effects" and "Haptic Feedback" settings.
class FeedbackService {
  FeedbackService({this.soundEnabled = true, this.hapticsEnabled = true});

  /// A service that never touches platform channels (used in tests).
  FeedbackService.silent() : soundEnabled = false, hapticsEnabled = false;

  bool soundEnabled;
  bool hapticsEnabled;

  void configure({required bool sound, required bool haptics}) {
    soundEnabled = sound;
    hapticsEnabled = haptics;
  }

  /// Light tap: selecting an option, toggling a setting.
  void selection() {
    if (hapticsEnabled) HapticFeedback.selectionClick();
    if (soundEnabled) SystemSound.play(SystemSoundType.click);
  }

  /// Stronger tap: confirming a decision or an answer.
  void confirm() {
    if (hapticsEnabled) HapticFeedback.mediumImpact();
    if (soundEnabled) SystemSound.play(SystemSoundType.click);
  }

  /// Completing a replay or a lesson.
  void success() {
    if (hapticsEnabled) HapticFeedback.heavyImpact();
    if (soundEnabled) SystemSound.play(SystemSoundType.click);
  }
}
