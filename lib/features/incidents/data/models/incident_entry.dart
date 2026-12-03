import 'package:equatable/equatable.dart';
import 'package:hold_short/features/incidents/data/models/incident.dart';
import 'package:hold_short/features/incidents/data/models/incident_enums.dart';

/// An [Incident] together with the learner's progress and lock state.
class IncidentEntry extends Equatable {
  const IncidentEntry({
    required this.incident,
    required this.status,
    required this.decisionsDone,
    required this.locked,
  });

  final Incident incident;
  final IncidentStatus status;
  final int decisionsDone;

  /// True for Pro incidents when Pro is not unlocked.
  final bool locked;

  int get totalDecisions => incident.decisions.length;

  double get progress => totalDecisions == 0 ? 0 : decisionsDone / totalDecisions;

  @override
  List<Object?> get props => [incident, status, decisionsDone, locked];
}
