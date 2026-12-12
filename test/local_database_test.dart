import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hold_short/core/database/local_database.dart';
import 'package:hold_short/features/incidents/data/incident_repository.dart';
import 'package:hold_short/features/incidents/data/incident_dummy_data.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as sqflite_ffi;

void main() {
  setUpAll(() {
    sqflite_ffi.sqfliteFfiInit();
    sqflite.databaseFactory = sqflite_ffi.databaseFactoryFfi;
  });

  late LocalDatabase database;

  setUp(() async {
    database = await LocalDatabase.openInMemory();
  });

  tearDown(() async {
    await database.close();
  });

  test('persists incident payloads, lock metadata and deletion tombstones', () async {
    final free = dummyIncidents.firstWhere((incident) => incident.isFree);
    final pro = dummyIncidents.firstWhere((incident) => !incident.isFree);
    await database.replaceIncidentCache(
      incidents: [free, pro],
      lockedIds: {'locked-case'},
      removedIds: {'removed-case'},
      userId: 'user-1',
    );

    final regularSnapshot = await database.readIncidentCache(userId: 'user-2', isPro: false);
    expect(regularSnapshot.incidents.map((incident) => incident.id), contains(free.id));
    expect(regularSnapshot.incidents.map((incident) => incident.id), isNot(contains(pro.id)));
    expect(regularSnapshot.lockedIds, contains('locked-case'));
    expect(regularSnapshot.removedIds, contains('removed-case'));

    final proSnapshot = await database.readIncidentCache(userId: 'user-1', isPro: true);
    expect(proSnapshot.incidents.map((incident) => incident.id), containsAll([free.id, pro.id]));
  });

  test('Pro cache entries remain private to the account that downloaded them', () async {
    final pro = dummyIncidents.firstWhere((incident) => !incident.isFree);
    await database.replaceIncidentCache(
      incidents: [pro],
      lockedIds: const {},
      removedIds: const {},
      userId: 'pro-user',
    );

    // A regular user downloads a restricted catalogue for the same device.
    await database.replaceIncidentCache(
      incidents: const [],
      lockedIds: {pro.id},
      removedIds: const {},
      userId: 'regular-user',
    );

    final anotherPro = await database.readIncidentCache(userId: 'another-pro', isPro: true);
    final originalPro = await database.readIncidentCache(userId: 'pro-user', isPro: true);
    final regular = await database.readIncidentCache(userId: 'regular-user', isPro: false);
    expect(anotherPro.incidents, isEmpty);
    expect(originalPro.incidents.map((incident) => incident.id), contains(pro.id));
    expect(originalPro.lockedIds, isNot(contains(pro.id)));
    expect(regular.lockedIds, contains(pro.id));
  });

  test('incident progress is durable and tracks synchronization state', () async {
    await database.upsertProgress(
      userId: 'user-1',
      incidentId: 'incident-1',
      chosenOptionIds: ['option-a', 'option-b'],
      isCompleted: false,
      debriefViewed: true,
    );

    var rows = await database.readProgress('user-1');
    expect(rows, hasLength(1));
    expect(rows.single.chosenOptionIds, ['option-a', 'option-b']);
    expect(rows.single.debriefViewed, isTrue);
    expect(rows.single.isSynced, isFalse);
    expect(await database.readUnsyncedProgress('user-1'), hasLength(1));

    await database.upsertProgress(
      userId: 'user-1',
      incidentId: 'incident-1',
      chosenOptionIds: ['option-a', 'option-b', 'option-c'],
      isCompleted: true,
      debriefViewed: true,
    );
    await database.markProgressSynced('user-1', 'incident-1');

    rows = await database.readProgress('user-1');
    expect(rows.single.isCompleted, isTrue);
    expect(rows.single.isSynced, isTrue);
    expect(await database.readUnsyncedProgress('user-1'), isEmpty);
    expect(await database.readProgress('different-user'), isEmpty);
  });

  test('completion remains completed when a learner starts replaying the incident again', () async {
    await database.upsertProgress(
      userId: 'user-1',
      incidentId: 'incident-1',
      chosenOptionIds: ['option-a'],
      isCompleted: true,
      debriefViewed: true,
    );
    await database.upsertProgress(
      userId: 'user-1',
      incidentId: 'incident-1',
      chosenOptionIds: ['option-b'],
      isCompleted: false,
      debriefViewed: false,
    );

    final saved = (await database.readProgress('user-1')).single;
    expect(saved.isCompleted, isTrue);
    expect(saved.debriefViewed, isTrue);
    expect(saved.chosenOptionIds, ['option-b']);
  });

  test('incident cache and progress survive closing and reopening the database', () async {
    final directory = await Directory.systemTemp.createTemp('hold_short_sqlite_');
    final path = '${directory.path}/hold_short_test.db';
    final free = dummyIncidents.firstWhere((incident) => incident.isFree);
    final firstConnection = await LocalDatabase.open(path: path);
    await firstConnection.replaceIncidentCache(
      incidents: [free],
      lockedIds: const {},
      removedIds: const {},
      userId: 'user-1',
    );
    await firstConnection.upsertProgress(
      userId: 'user-1',
      incidentId: free.id,
      chosenOptionIds: ['persisted-option'],
      isCompleted: true,
      debriefViewed: true,
    );
    await firstConnection.close();

    final secondConnection = await LocalDatabase.open(path: path);
    final cached = await secondConnection.readIncidentCache(userId: 'user-1', isPro: false);
    final progress = await secondConnection.readProgress('user-1');
    expect(cached.incidents.map((incident) => incident.id), contains(free.id));
    expect(progress, hasLength(1));
    expect(progress.single.chosenOptionIds, ['persisted-option']);
    expect(progress.single.isCompleted, isTrue);
    await secondConnection.close();
    await directory.delete(recursive: true);
  });

  test('offline IncidentRepository restores replay progress from SQLite', () async {
    final firstSession = IncidentRepository(
      database: database,
      latency: Duration.zero,
    );
    firstSession.saveProgress('ac759', ['ac759-1a', 'ac759-2b']);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    firstSession.dispose();

    final reopenedSession = IncidentRepository(
      database: database,
      latency: Duration.zero,
    );
    await reopenedSession.fetchIncidents();
    expect(reopenedSession.progressFor('ac759'), ['ac759-1a', 'ac759-2b']);
    expect(reopenedSession.statusOf('ac759').name, 'inProgress');
    reopenedSession.dispose();
  });
}
