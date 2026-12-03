import 'package:equatable/equatable.dart';

/// One answer the learner can choose, with what happens next.
class DecisionOption extends Equatable {
  const DecisionOption({
    required this.id,
    required this.text,
    required this.consequence,
    required this.whyItMatters,
  });

  final String id;
  final String text;

  /// Shown under "What happens next?".
  final String consequence;

  /// Shown in the "Why this matters" card.
  final String whyItMatters;

  @override
  List<Object?> get props => [id];
}

/// A decision point in an incident replay.
class Decision extends Equatable {
  const Decision({
    required this.id,
    required this.timeLabel,
    required this.situation,
    required this.options,
    this.question = 'What would you do\nin this situation?',
  });

  final String id;

  /// e.g. "T+00 minutes".
  final String timeLabel;
  final String situation;
  final String question;
  final List<DecisionOption> options;

  DecisionOption? optionById(String optionId) {
    for (final option in options) {
      if (option.id == optionId) return option;
    }
    return null;
  }

  @override
  List<Object?> get props => [id];
}
