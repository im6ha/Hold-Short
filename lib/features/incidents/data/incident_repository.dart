import 'dart:async';

import 'package:hold_short/core/config/app_config.dart';
import 'package:hold_short/features/incidents/data/incident_dummy_data.dart';
import 'package:hold_short/features/incidents/data/models/incident.dart';
import 'package:hold_short/features/incidents/data/models/incident_enums.dart';
import 'package:hold_short/features/incidents/data/models/incident_entry.dart';
import 'package:hold_short/features/incidents/data/models/replay_progress.dart';

/// Local, in-memory stand-in for a backend: serves the dummy incidents and
/// keeps the learner's replay progress. Cubits listen to [changes] so every
/// screen reflects progress made anywhere else in the app.
class IncidentRepository {
  IncidentRepository({
    List<Incident>? incidents,
    Set<String>? completedIds,
    Set<String>? viewedDebriefIds,
    Map<String, List<String>>? progress,
    this.latency = AppConfig.simulatedLatency,
  })  : _incidents = List<Incident>.of(incidents ?? dummyIncidents),
        _completed = Set<String>.of(completedIds ?? dummyCompletedIncidentIds),
        _viewedDebriefs = Set<String>.of(viewedDebriefIds ?? dummyViewedDebriefIds),
        _progress = {
          for (final entry in (progress ?? dummyReplayProgress).entries)
            entry.key: List<String>.of(entry.value),
        };

  final Duration latency;
  final List<Incident> _incidents;
  final Set<String> _completed;
  final Set<String> _viewedDebriefs;

  /// Insertion-ordered: the last key is the most recently active replay.
  final Map<String, List<String>> _progress;

  final StreamController<void> _changes = StreamController<void>.broadcast();

  /// Fires whenever progress changes.
  Stream<void> get changes => _changes.stream;

  // ---------------------------------------------------------------- queries

  /// Simulates a network fetch of the incident list.
  Future<List<Incident>> fetchIncidents() async {
    await Future<void>.delayed(latency);
    return List<Incident>.unmodifiable(_incidents);
  }

  /// Synchronous access to the already "downloaded" incidents.
  List<Incident> get incidents => List<Incident>.unmodifiable(_incidents);

  Incident? findById(String id) {
    for (final incident in _incidents) {
      if (incident.id == id) return incident;
    }
    return null;
  }

  Incident? get featuredIncident => findById(AppConfig.featuredIncidentId);

  int get totalCount => _incidents.length;
  int get completedCount => _completed.length;
  Set<String> get completedIds => Set<String>.unmodifiable(_completed);
  bool get hasViewedDebrief => _viewedDebriefs.isNotEmpty;

  IncidentStatus statusOf(String id) {
    if (_completed.contains(id)) return IncidentStatus.completed;
    if (_progress.containsKey(id)) return IncidentStatus.inProgress;
    return IncidentStatus.notStarted;
  }

  List<String> progressFor(String id) => List<String>.of(_progress[id] ?? const <String>[]);

  /// Most recently active unfinished replay, if any.
  ReplayProgress? get latestProgress {
    if (_progress.isEmpty) return null;
    final last = _progress.entries.last;
    return ReplayProgress(incidentId: last.key, chosenOptionIds: List<String>.of(last.value));
  }

  IncidentEntry entryFor(Incident incident, {required bool isPro}) {
    return IncidentEntry(
      incident: incident,
      status: statusOf(incident.id),
      decisionsDone: _progress[incident.id]?.length ?? 0,
      locked: !incident.isFree && !isPro,
    );
  }

  // --------------------------------------------------------------- commands

  void saveProgress(String incidentId, List<String> chosenOptionIds) {
    _progress.remove(incidentId); // re-insert so it becomes the latest
    _progress[incidentId] = List<String>.of(chosenOptionIds);
    _notify();
  }

  void clearProgress(String incidentId) {
    if (_progress.remove(incidentId) != null) _notify();
  }

  void markDebriefViewed(String incidentId) {
    if (_viewedDebriefs.add(incidentId)) _notify();
  }

  void completeReplay(String incidentId) {
    _completed.add(incidentId);
    _viewedDebriefs.add(incidentId);
    _progress.remove(incidentId);
    _notify();
  }

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }

  void dispose() {
    _changes.close();
  }
}
