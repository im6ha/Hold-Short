part of 'replay_cubit.dart';

enum ReplayStatus { loading, ready, notFound }

enum ReplayPhase { decision, consequence, debrief }

class ReplayState extends Equatable {
  const ReplayState({
    this.status = ReplayStatus.loading,
    this.incident,
    this.phase = ReplayPhase.decision,
    this.decisionIndex = 0,
    this.selectedOptionId,
    this.chosenOptionIds = const [],
    this.completed = false,
  });

  final ReplayStatus status;
  final Incident? incident;
  final ReplayPhase phase;

  /// Zero-based index of the current decision.
  final int decisionIndex;

  /// Option highlighted on the Decision screen (not yet confirmed).
  final String? selectedOptionId;

  /// Confirmed option ids, one per completed decision.
  final List<String> chosenOptionIds;
  final bool completed;

  int get totalDecisions => incident?.decisions.length ?? 0;

  bool get isLastDecision => decisionIndex >= totalDecisions - 1;

  bool get canConfirm => selectedOptionId != null;

  Decision? get currentDecision {
    final current = incident;
    if (current == null || decisionIndex < 0 || decisionIndex >= current.decisions.length) {
      return null;
    }
    return current.decisions[decisionIndex];
  }

  /// The option confirmed for the current decision (Consequence screen).
  DecisionOption? get chosenOption {
    final decision = currentDecision;
    if (decision == null || decisionIndex >= chosenOptionIds.length) return null;
    return decision.optionById(chosenOptionIds[decisionIndex]);
  }

  /// Text of every confirmed choice, in order (Debrief timeline).
  List<String> get chosenTexts {
    final current = incident;
    if (current == null) return const [];
    final texts = <String>[];
    for (var i = 0; i < chosenOptionIds.length && i < current.decisions.length; i++) {
      final option = current.decisions[i].optionById(chosenOptionIds[i]);
      if (option != null) texts.add(option.text);
    }
    return texts;
  }

  ReplayState copyWith({
    ReplayPhase? phase,
    int? decisionIndex,
    String? selectedOptionId,
    bool clearSelection = false,
    List<String>? chosenOptionIds,
    bool? completed,
  }) {
    return ReplayState(
      status: status,
      incident: incident,
      phase: phase ?? this.phase,
      decisionIndex: decisionIndex ?? this.decisionIndex,
      selectedOptionId: clearSelection ? null : (selectedOptionId ?? this.selectedOptionId),
      chosenOptionIds: chosenOptionIds ?? this.chosenOptionIds,
      completed: completed ?? this.completed,
    );
  }

  @override
  List<Object?> get props => [
        status,
        incident,
        phase,
        decisionIndex,
        selectedOptionId,
        chosenOptionIds,
        completed,
      ];
}
