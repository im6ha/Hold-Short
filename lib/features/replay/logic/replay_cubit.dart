import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/analytics/analytics_service.dart';
import 'package:hold_short/core/services/feedback_service.dart';
import 'package:hold_short/features/incidents/data/incident_repository.dart';
import 'package:hold_short/features/incidents/data/models/decision.dart';
import 'package:hold_short/features/incidents/data/models/incident.dart';

part 'replay_state.dart';

/// Drives one incident replay: Decision -> Consequence -> (next) -> Debrief.
/// Confirmed choices are saved to the repository after every decision, so a
/// replay can be left and continued later from Home or the briefing.
class ReplayCubit extends Cubit<ReplayState> {
  ReplayCubit(
    this._incidents,
    this._feedback, {
    AnalyticsService analytics = const AnalyticsService(),
  })  : _analytics = analytics,
        super(const ReplayState());

  final IncidentRepository _incidents;
  final FeedbackService _feedback;
  final AnalyticsService _analytics;

  void start(String incidentId, {bool resume = false}) {
    final incident = _incidents.findById(incidentId);
    if (incident == null) {
      emit(const ReplayState(status: ReplayStatus.notFound));
      return;
    }

    _analytics.logEvent(
      'incident_replay_started',
      parameters: {'incident_id': incidentId, 'resumed': resume ? 1 : 0},
    );
    final total = incident.decisions.length;
    var saved = <String>[];
    if (resume) {
      saved = _incidents.progressFor(incidentId);
      if (saved.length > total) saved = saved.sublist(0, total);
    } else {
      _incidents.clearProgress(incidentId);
    }

    if (saved.length >= total) {
      _incidents.markDebriefViewed(incidentId);
      emit(
        ReplayState(
          status: ReplayStatus.ready,
          incident: incident,
          phase: ReplayPhase.debrief,
          decisionIndex: total - 1,
          chosenOptionIds: saved,
        ),
      );
      return;
    }

    emit(
      ReplayState(
        status: ReplayStatus.ready,
        incident: incident,
        phase: ReplayPhase.decision,
        decisionIndex: saved.length,
        chosenOptionIds: saved,
      ),
    );
  }

  void selectOption(String optionId) {
    if (state.phase != ReplayPhase.decision || state.selectedOptionId == optionId) return;
    _feedback.selection();
    emit(state.copyWith(selectedOptionId: optionId));
  }

  /// "Confirm Decision": saves the choice and shows its consequence.
  void confirmDecision() {
    final incident = state.incident;
    final selected = state.selectedOptionId;
    if (incident == null || selected == null || state.phase != ReplayPhase.decision) return;

    final chosen = [...state.chosenOptionIds.take(state.decisionIndex), selected];
    _incidents.saveProgress(incident.id, chosen);
    _analytics.logEvent(
      'incident_decision_confirmed',
      parameters: {'incident_id': incident.id, 'decision_index': state.decisionIndex},
    );
    _feedback.confirm();
    emit(
      state.copyWith(
        phase: ReplayPhase.consequence,
        chosenOptionIds: chosen,
        clearSelection: true,
      ),
    );
  }

  /// "Continue to Next Decision": next decision, or the debrief after the last.
  void continueFlow() {
    final incident = state.incident;
    if (incident == null || state.phase != ReplayPhase.consequence) return;

    if (state.isLastDecision) {
      _incidents.markDebriefViewed(incident.id);
      emit(state.copyWith(phase: ReplayPhase.debrief));
    } else {
      emit(
        state.copyWith(
          phase: ReplayPhase.decision,
          decisionIndex: state.decisionIndex + 1,
          clearSelection: true,
        ),
      );
    }
  }

  /// "Complete Replay": marks the incident completed (unlocks logbook items).
  void completeReplay() {
    final incident = state.incident;
    if (incident == null || state.phase != ReplayPhase.debrief || state.completed) return;
    _incidents.completeReplay(incident.id);
    _feedback.success();
    emit(state.copyWith(completed: true));
  }
}
