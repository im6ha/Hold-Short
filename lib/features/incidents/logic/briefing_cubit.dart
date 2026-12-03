import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/features/incidents/data/incident_repository.dart';
import 'package:hold_short/features/incidents/data/models/incident.dart';

part 'briefing_state.dart';

/// Scenario Briefing: loads one incident and whether a replay is in progress.
class BriefingCubit extends Cubit<BriefingState> {
  BriefingCubit(this._incidents) : super(const BriefingState()) {
    _subscription = _incidents.changes.listen((_) => _refresh());
  }

  final IncidentRepository _incidents;
  late final StreamSubscription<void> _subscription;

  void load(String incidentId) {
    final incident = _incidents.findById(incidentId);
    if (incident == null) {
      emit(const BriefingState(status: BriefingStatus.notFound));
      return;
    }
    emit(_build(incident));
  }

  void _refresh() {
    final incident = state.incident;
    if (incident != null) emit(_build(incident));
  }

  BriefingState _build(Incident incident) {
    final done = _incidents.progressFor(incident.id).length;
    return BriefingState(
      status: BriefingStatus.loaded,
      incident: incident,
      decisionsDone: done,
    );
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
