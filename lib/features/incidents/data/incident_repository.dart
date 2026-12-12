import 'dart:async';

import 'package:hold_short/core/analytics/analytics_service.dart';
import 'package:hold_short/core/config/app_config.dart';
import 'package:hold_short/core/database/local_database.dart';
import 'package:hold_short/core/services/api_client.dart';
import 'package:hold_short/features/auth/data/auth_repository.dart';
import 'package:hold_short/features/incidents/data/incident_dummy_data.dart';
import 'package:hold_short/features/incidents/data/models/incident.dart';
import 'package:hold_short/features/incidents/data/models/incident_enums.dart';
import 'package:hold_short/features/incidents/data/models/incident_entry.dart';
import 'package:hold_short/features/incidents/data/models/incident_serialization.dart';
import 'package:hold_short/features/incidents/data/models/replay_progress.dart';

/// Serves bundled offline incidents, cached server incidents and admin-managed
/// scenarios. Replay progress is persisted locally first and synchronized with
/// the server whenever a signed-in user has a working connection.
class IncidentRepository {
  IncidentRepository({
    List<Incident>? incidents,
    Set<String>? completedIds,
    Set<String>? viewedDebriefIds,
    Map<String, List<String>>? progress,
    this.api,
    this.auth,
    this.database,
    AnalyticsService analytics = const AnalyticsService(),
    this.latency = AppConfig.simulatedLatency,
  })  : _incidents = List<Incident>.of(incidents ?? dummyIncidents),
        _analytics = analytics,
        _completed = Set<String>.of(completedIds ?? dummyCompletedIncidentIds),
        _viewedDebriefs = Set<String>.of(viewedDebriefIds ?? dummyViewedDebriefIds),
        _progress = {
          for (final entry in (progress ?? dummyReplayProgress).entries)
            entry.key: List<String>.of(entry.value),
        };

  final Duration latency;
  final ApiClient? api;
  final AuthRepository? auth;
  final LocalDatabase? database;
  final AnalyticsService _analytics;
  final List<Incident> _incidents;
  final List<Incident> _managedIncidents = [];
  final Set<String> _lockedIncidentIds = {};
  final Set<String> _removedIncidentIds = {};
  final Set<String> _completed;
  final Set<String> _viewedDebriefs;

  /// Insertion-ordered: the last key is the most recently active replay.
  final Map<String, List<String>> _progress;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  String? _loadedProgressUserKey;
  Future<void>? _progressSync;

  Stream<void> get changes => _changes.stream;

  String get _userKey => auth?.currentUser?.id.toString() ?? 'guest';
  bool get _isSignedIn => auth?.currentUser != null;

  // ---------------------------------------------------------------- queries

  Future<List<Incident>> fetchIncidents() async {
    await Future<void>.delayed(latency);
    final client = api;
    var fetchedFromServer = false;
    if (client != null) {
      try {
        final repository = auth;
        final response = repository == null
            ? await client.get('/api/incidents')
            : await repository.withAccessToken(
                (token) => client.get('/api/incidents', token: token),
              );
        final raw = response['incidents'];
        if (raw is List) {
          _managedIncidents
            ..clear()
            ..addAll(raw.whereType<Map<String, dynamic>>().map(IncidentJson.fromJson));
          _lockedIncidentIds
            ..clear()
            ..addAll((response['locked_ids'] as List? ?? const []).whereType<String>());
          _removedIncidentIds
            ..clear()
            ..addAll((response['removed_ids'] as List? ?? const []).whereType<String>());
          fetchedFromServer = true;
          await database?.replaceIncidentCache(
            incidents: incidents,
            lockedIds: _lockedIncidentIds,
            removedIds: _removedIncidentIds,
            userId: _userKey == 'guest' ? '' : _userKey,
          );
          await _syncCatalogueManifest();
          await _restoreAndSyncProgress();
          await _analytics.logEvent(
            'incident_catalogue_loaded',
            parameters: {'incident_count': incidents.length},
          );
        }
      } on Exception {
        // Offline mode: use the last successful on-device catalogue snapshot.
      }
    }

    if (!fetchedFromServer) {
      await _restoreCachedIncidents();
      await _restoreLocalProgress();
    }
    return incidents;
  }

  Future<void> _restoreCachedIncidents() async {
    final db = database;
    if (db == null) return;
    final snapshot = await db.readIncidentCache(
      userId: _userKey == 'guest' ? '' : _userKey,
      isPro: auth?.currentUser?.isPro == true || auth?.currentUser?.isAdmin == true,
    );
    _managedIncidents
      ..clear()
      ..addAll(snapshot.incidents);
    _lockedIncidentIds
      ..clear()
      ..addAll(snapshot.lockedIds);
    _removedIncidentIds
      ..clear()
      ..addAll(snapshot.removedIds);
  }

  Future<void> _syncCatalogueManifest() async {
    final repository = auth;
    final client = api;
    if (repository == null || client == null || !_isSignedIn) return;

    final byId = <String, Incident>{for (final item in _incidents) item.id: item};
    for (final item in _managedIncidents) {
      byId[item.id] = item;
    }
    final entries = [
      for (final item in byId.values) {'id': item.id, 'is_free': item.isFree},
      for (final id in _lockedIncidentIds)
        if (!byId.containsKey(id)) {'id': id, 'is_free': false},
    ];
    try {
      await repository.withAccessToken((token) => client.post(
            '/api/progress/catalogue',
            token: token,
            body: {'incidents': entries, 'removed_ids': _removedIncidentIds.toList()},
          ));
    } on Exception {
      // Catalogue manifest can be synchronized the next time the app is online.
    }
  }

  /// Downloads and merges server progress with any unsynchronized local work.
  Future<void> _restoreAndSyncProgress() async {
    await _restoreLocalProgress();
    final repository = auth;
    final client = api;
    final db = database;
    if (repository == null || client == null || db == null || !_isSignedIn) return;

    try {
      final response = await repository.withAccessToken(
        (token) => client.get('/api/progress', token: token),
      );
      final localRows = await db.readProgress(_userKey);
      final localById = {for (final item in localRows) item.incidentId: item};
      final remoteRaw = response['progress'];
      final remoteRows = remoteRaw is List ? remoteRaw.whereType<Map<String, dynamic>>() : const <Map<String, dynamic>>[];
      final remoteById = <String, Map<String, dynamic>>{
        for (final item in remoteRows)
          if (item['incident_id'] is String) item['incident_id'] as String: item,
      };

      for (final remote in remoteById.values) {
        final id = remote['incident_id'] as String;
        final local = localById[id];
        final remoteUpdated = DateTime.tryParse(remote['updated_at'] as String? ?? '')?.toUtc();
        if (local != null && (!local.isSynced || (remoteUpdated != null && local.updatedAt.isAfter(remoteUpdated)))) {
          await _sendProgressToServer(
            id,
            local.chosenOptionIds,
            isCompleted: local.isCompleted,
            debriefViewed: local.debriefViewed,
          );
          await db.markProgressSynced(_userKey, id);
        } else {
          final choices = remote['chosen_option_ids'];
          final chosen = choices is List ? choices.whereType<String>().toList() : <String>[];
          await db.upsertProgress(
            userId: _userKey,
            incidentId: id,
            chosenOptionIds: chosen,
            isCompleted: remote['is_completed'] == true,
            debriefViewed: remote['debrief_viewed'] == true,
            updatedAt: remoteUpdated,
            synced: true,
          );
        }
      }

      // Offline changes for incidents not yet present on the server are queued
      // here too. A catalogue manifest is uploaded before this method runs.
      for (final local in await db.readUnsyncedProgress(_userKey)) {
        await _sendProgressToServer(
          local.incidentId,
          local.chosenOptionIds,
          isCompleted: local.isCompleted,
          debriefViewed: local.debriefViewed,
        );
        await db.markProgressSynced(_userKey, local.incidentId);
      }
      await _reloadProgressFromDatabase();
    } on Exception {
      // Local progress remains durable and will retry on the next catalogue load.
    }
  }

  Future<void> _restoreLocalProgress() async {
    if (database == null || _loadedProgressUserKey == _userKey) return;
    await _reloadProgressFromDatabase();
    _loadedProgressUserKey = _userKey;
  }

  Future<void> _reloadProgressFromDatabase() async {
    final db = database;
    if (db == null) return;
    final rows = await db.readProgress(_userKey);
    _completed.clear();
    _viewedDebriefs.clear();
    _progress.clear();
    for (final row in rows) {
      if (row.isCompleted) {
        _completed.add(row.incidentId);
      } else if (row.chosenOptionIds.isNotEmpty) {
        _progress[row.incidentId] = List<String>.of(row.chosenOptionIds);
      }
      if (row.debriefViewed) _viewedDebriefs.add(row.incidentId);
    }
    _notify();
  }

  /// Synchronous access to bundled and the most recently downloaded incidents.
  List<Incident> get bundledIncidents => List<Incident>.unmodifiable(_incidents);

  List<Incident> get incidents {
    final managedById = {for (final incident in _managedIncidents) incident.id: incident};
    final merged = <Incident>[];
    for (final bundled in _incidents) {
      if (_removedIncidentIds.contains(bundled.id)) continue;
      merged.add(managedById.remove(bundled.id) ?? bundled);
    }
    merged.addAll(managedById.values.where((incident) => !_removedIncidentIds.contains(incident.id)));
    return List<Incident>.unmodifiable(merged);
  }

  Incident? findById(String id) {
    for (final incident in incidents) {
      if (incident.id == id) return incident;
    }
    return null;
  }

  Incident? get featuredIncident => findById(AppConfig.featuredIncidentId);

  bool isLocked(String id, {required bool isPro}) {
    if (isPro) return false;
    final incident = findById(id);
    return _lockedIncidentIds.contains(id) || (incident != null && !incident.isFree);
  }

  int get totalCount => incidents.length;
  int get completedCount => _completed.length;
  Set<String> get completedIds => Set<String>.unmodifiable(_completed);
  bool get hasViewedDebrief => _viewedDebriefs.isNotEmpty;

  IncidentStatus statusOf(String id) {
    if (_completed.contains(id)) return IncidentStatus.completed;
    if (_progress.containsKey(id)) return IncidentStatus.inProgress;
    return IncidentStatus.notStarted;
  }

  List<String> progressFor(String id) => List<String>.of(_progress[id] ?? const <String>[]);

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
      locked: isLocked(incident.id, isPro: isPro),
    );
  }

  // --------------------------------------------------------------- commands

  void saveProgress(String incidentId, List<String> chosenOptionIds) {
    _progress.remove(incidentId);
    _progress[incidentId] = List<String>.of(chosenOptionIds);
    _persistAndSyncProgress(incidentId, chosenOptionIds, isCompleted: false, debriefViewed: false);
    _notify();
  }

  void clearProgress(String incidentId) {
    if (_progress.remove(incidentId) != null) {
      _persistAndSyncProgress(incidentId, const [], isCompleted: false, debriefViewed: false);
      _notify();
    }
  }

  void markDebriefViewed(String incidentId) {
    if (_viewedDebriefs.add(incidentId)) {
      _persistAndSyncProgress(
        incidentId,
        _progress[incidentId] ?? const [],
        isCompleted: _completed.contains(incidentId),
        debriefViewed: true,
      );
      _notify();
    }
  }

  void completeReplay(String incidentId) {
    final choices = List<String>.of(_progress.remove(incidentId) ?? const []);
    _completed.add(incidentId);
    _viewedDebriefs.add(incidentId);
    _persistAndSyncProgress(incidentId, choices, isCompleted: true, debriefViewed: true);
    _analytics.logEvent('incident_replay_completed', parameters: {'incident_id': incidentId});
    _notify();
  }

  void _persistAndSyncProgress(
    String incidentId,
    List<String> chosenOptionIds, {
    required bool isCompleted,
    required bool debriefViewed,
  }) {
    final previous = _progressSync ?? Future<void>.value();
    _progressSync = previous.then((_) => _writeAndSyncProgress(
          incidentId,
          chosenOptionIds,
          isCompleted: isCompleted,
          debriefViewed: debriefViewed,
        )).catchError((_) {
          // A failed sync is retried from the durable unsynced SQLite row.
        });
    unawaited(_progressSync!);
  }

  Future<void> _writeAndSyncProgress(
    String incidentId,
    List<String> chosenOptionIds, {
    required bool isCompleted,
    required bool debriefViewed,
  }) async {
    try {
      await database?.upsertProgress(
        userId: _userKey,
        incidentId: incidentId,
        chosenOptionIds: chosenOptionIds,
        isCompleted: isCompleted,
        debriefViewed: debriefViewed,
      );
    } on Exception {
      // In-memory state is still updated; the next replay load can retry.
    }
    if (_isSignedIn) {
      try {
        await _sendProgressToServer(
          incidentId,
          chosenOptionIds,
          isCompleted: isCompleted,
          debriefViewed: debriefViewed,
        );
        await database?.markProgressSynced(_userKey, incidentId);
      } on Exception {
        // The local row remains unsynced and will be retried on the next load.
      }
    }
  }

  Future<void> _sendProgressToServer(
    String incidentId,
    List<String> chosenOptionIds, {
    required bool isCompleted,
    required bool debriefViewed,
  }) async {
    final client = api;
    final repository = auth;
    if (client == null || repository == null || !_isSignedIn) return;
    await repository.withAccessToken((token) => client.put(
          '/api/progress/${Uri.encodeComponent(incidentId)}',
          token: token,
          body: {
            'chosen_option_ids': chosenOptionIds,
            'is_completed': isCompleted,
            'debrief_viewed': debriefViewed,
          },
        ));
  }

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }

  void dispose() {
    _changes.close();
  }
}
