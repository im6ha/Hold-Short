part of 'briefing_cubit.dart';

enum BriefingStatus { loading, loaded, notFound }

class BriefingState extends Equatable {
  const BriefingState({
    this.status = BriefingStatus.loading,
    this.incident,
    this.decisionsDone = 0,
  });

  final BriefingStatus status;
  final Incident? incident;
  final int decisionsDone;

  /// True when the learner already started this replay and can continue it.
  bool get hasProgress => decisionsDone > 0;

  @override
  List<Object?> get props => [status, incident, decisionsDone];
}
