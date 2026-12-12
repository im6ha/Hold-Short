import 'dart:convert';

import 'package:hold_short/features/incidents/data/models/incident.dart';
import 'package:hold_short/features/incidents/data/models/incident_serialization.dart';
import 'package:sqflite/sqflite.dart';

/// On-device persistence for downloaded incident content and replay progress.
///
/// Public/free incidents are shared on the device. Pro-only incidents are
/// scoped to the account that downloaded them, so signing in as a regular user
/// cannot expose another account's cached Pro content.
class LocalDatabase {
  LocalDatabase._(this._database);

  final Database _database;

  static const int schemaVersion = 1;

  static Future<LocalDatabase> open({String? path}) async {
    final databasePath = path ?? '${await getDatabasesPath()}/hold_short_local.db';
    final database = await openDatabase(
      databasePath,
      version: schemaVersion,
      onCreate: (db, version) async => _createSchema(db),
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 1) await _createSchema(db);
      },
    );
    return LocalDatabase._(database);
  }

  static Future<LocalDatabase> openInMemory() => open(path: inMemoryDatabasePath);

  static Future<void> _createSchema(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE cached_incidents (
        incident_id TEXT NOT NULL,
        owner_user_id TEXT NOT NULL DEFAULT '',
        payload TEXT,
        is_free INTEGER NOT NULL DEFAULT 1,
        is_locked INTEGER NOT NULL DEFAULT 0,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL,
        PRIMARY KEY (incident_id, owner_user_id)
      )
    ''');
    await db.execute('''
      CREATE INDEX idx_cached_incidents_owner
      ON cached_incidents(owner_user_id, is_deleted)
    ''');
    await db.execute('''
      CREATE TABLE incident_progress (
        user_id TEXT NOT NULL,
        incident_id TEXT NOT NULL,
        chosen_option_ids TEXT NOT NULL DEFAULT '[]',
        is_completed INTEGER NOT NULL DEFAULT 0,
        debrief_viewed INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL,
        synced_at TEXT,
        PRIMARY KEY (user_id, incident_id)
      )
    ''');
    await db.execute('''
      CREATE INDEX idx_incident_progress_user_updated
      ON incident_progress(user_id, updated_at DESC)
    ''');
  }

  String _now() => DateTime.now().toUtc().toIso8601String();

  Future<void> replaceIncidentCache({
    required List<Incident> incidents,
    required Set<String> lockedIds,
    required Set<String> removedIds,
    required String userId,
  }) async {
    final now = _now();
    await _database.transaction((txn) async {
      // Shared rows are refreshed on every successful catalogue request;
      // private rows belonging to another account are left untouched.
      await txn.delete(
        'cached_incidents',
        where: 'owner_user_id = ? OR owner_user_id = ?',
        whereArgs: ['', userId],
      );

      for (final incident in incidents) {
        final owner = incident.isFree ? '' : userId;
        if (owner.isEmpty && !incident.isFree) continue;
        await txn.insert(
          'cached_incidents',
          {
            'incident_id': incident.id,
            'owner_user_id': owner,
            'payload': jsonEncode(IncidentJson.toJson(incident)),
            'is_free': incident.isFree ? 1 : 0,
            'is_locked': 0,
            'is_deleted': 0,
            'updated_at': now,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      for (final id in lockedIds) {
        await txn.insert(
          'cached_incidents',
          {
            'incident_id': id,
            'owner_user_id': '',
            'payload': null,
            'is_free': 0,
            'is_locked': 1,
            'is_deleted': 0,
            'updated_at': now,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      for (final id in removedIds) {
        await txn.insert(
          'cached_incidents',
          {
            'incident_id': id,
            'owner_user_id': '',
            'payload': null,
            'is_free': 1,
            'is_locked': 0,
            'is_deleted': 1,
            'updated_at': now,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<CachedIncidentSnapshot> readIncidentCache({required String userId, required bool isPro}) async {
    final rows = await _database.query(
      'cached_incidents',
      where: isPro
          ? '(owner_user_id = ? OR owner_user_id = ?) '
          : "owner_user_id = ?",
      whereArgs: isPro ? ['', userId] : [''],
      orderBy: 'updated_at ASC',
    );
    final incidentsById = <String, Incident>{};
    final locked = <String>{};
    final removed = <String>{};
    for (final row in rows) {
      final id = row['incident_id'] as String;
      if (row['is_deleted'] == 1) {
        removed.add(id);
        continue;
      }
      if (row['is_locked'] == 1) {
        locked.add(id);
        continue;
      }
      final payload = row['payload'];
      if (payload is! String) continue;
      try {
        final decoded = jsonDecode(payload);
        if (decoded is Map<String, dynamic>) {
          incidentsById[id] = IncidentJson.fromJson(decoded);
        }
      } on FormatException {
        // A corrupt cache entry is ignored; the next online refresh replaces it.
      } on TypeError {
        // Valid JSON with an outdated shape is treated as a corrupt cache row.
      }
    }
    // A private Pro payload and a shared locked placeholder may coexist after
    // another account refreshes the catalogue. Keep the payload for its owner.
    locked.removeAll(incidentsById.keys);
    return CachedIncidentSnapshot(
      incidents: incidentsById.values.toList(growable: false),
      lockedIds: locked,
      removedIds: removed,
    );
  }

  Future<void> upsertProgress({
    required String userId,
    required String incidentId,
    required List<String> chosenOptionIds,
    required bool isCompleted,
    required bool debriefViewed,
    DateTime? updatedAt,
    bool synced = false,
  }) async {
    final timestamp = (updatedAt ?? DateTime.now()).toUtc().toIso8601String();
    await _database.transaction((txn) async {
      final existing = await txn.query(
        'incident_progress',
        columns: ['is_completed', 'debrief_viewed'],
        where: 'user_id = ? AND incident_id = ?',
        whereArgs: [userId, incidentId],
        limit: 1,
      );
      final wasCompleted = existing.isNotEmpty && existing.first['is_completed'] == 1;
      final hadViewedDebrief = existing.isNotEmpty && existing.first['debrief_viewed'] == 1;
      await txn.insert(
        'incident_progress',
        {
          'user_id': userId,
          'incident_id': incidentId,
          'chosen_option_ids': jsonEncode(chosenOptionIds),
          // A replay may be restarted, but historical completion remains true.
          'is_completed': (isCompleted || wasCompleted) ? 1 : 0,
          'debrief_viewed': (debriefViewed || hadViewedDebrief) ? 1 : 0,
          'updated_at': timestamp,
          'synced_at': synced ? _now() : null,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<List<LocalIncidentProgress>> readProgress(String userId) async {
    final rows = await _database.query(
      'incident_progress',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'updated_at ASC',
    );
    return rows.map(LocalIncidentProgress.fromRow).toList();
  }

  Future<List<LocalIncidentProgress>> readUnsyncedProgress(String userId) async {
    final rows = await _database.query(
      'incident_progress',
      where: 'user_id = ? AND synced_at IS NULL',
      whereArgs: [userId],
    );
    return rows.map(LocalIncidentProgress.fromRow).toList();
  }

  Future<void> markProgressSynced(String userId, String incidentId) async {
    await _database.update(
      'incident_progress',
      {'synced_at': _now()},
      where: 'user_id = ? AND incident_id = ?',
      whereArgs: [userId, incidentId],
    );
  }

  Future<void> close() => _database.close();
}

class CachedIncidentSnapshot {
  const CachedIncidentSnapshot({
    required this.incidents,
    required this.lockedIds,
    required this.removedIds,
  });

  final List<Incident> incidents;
  final Set<String> lockedIds;
  final Set<String> removedIds;
}

class LocalIncidentProgress {
  const LocalIncidentProgress({
    required this.userId,
    required this.incidentId,
    required this.chosenOptionIds,
    required this.isCompleted,
    required this.debriefViewed,
    required this.updatedAt,
    required this.isSynced,
  });

  final String userId;
  final String incidentId;
  final List<String> chosenOptionIds;
  final bool isCompleted;
  final bool debriefViewed;
  final DateTime updatedAt;
  final bool isSynced;

  factory LocalIncidentProgress.fromRow(Map<String, Object?> row) {
    final decoded = jsonDecode(row['chosen_option_ids'] as String);
    return LocalIncidentProgress(
      userId: row['user_id'] as String,
      incidentId: row['incident_id'] as String,
      chosenOptionIds: decoded is List ? decoded.whereType<String>().toList() : const [],
      isCompleted: row['is_completed'] == 1,
      debriefViewed: row['debrief_viewed'] == 1,
      updatedAt: DateTime.parse(row['updated_at'] as String).toUtc(),
      isSynced: row['synced_at'] != null,
    );
  }
}
