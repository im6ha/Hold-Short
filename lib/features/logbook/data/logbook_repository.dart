import 'dart:async';

import 'package:hold_short/core/config/app_config.dart';
import 'package:hold_short/features/academy/data/lesson_repository.dart';
import 'package:hold_short/features/incidents/data/incident_repository.dart';
import 'package:hold_short/features/logbook/data/logbook_dummy_data.dart';
import 'package:hold_short/features/logbook/data/models/logbook_models.dart';

/// Derives the Pilot Logbook from incident and lesson progress.
class LogbookRepository {
  LogbookRepository(
    this._incidents,
    this._lessons, {
    this.latency = AppConfig.simulatedLatency,
  });

  final IncidentRepository _incidents;
  final LessonRepository _lessons;
  final Duration latency;

  /// Streams that signal that the logbook should be rebuilt.
  List<Stream<void>> get changeStreams => [_incidents.changes, _lessons.changes];

  Future<LogbookSummary> fetchSummary() async {
    await Future<void>.delayed(latency);
    return buildSummary();
  }

  LogbookSummary buildSummary() {
    final replaysDone = _incidents.completedCount;
    final lessonsDone = _lessons.completedCount;

    final earned = <AchievementKind, bool>{
      AchievementKind.firstReplay: replaysDone >= 1,
      AchievementKind.firstDebrief: _incidents.hasViewedDebrief,
      AchievementKind.atcBeginner: lessonsDone >= 1,
    };

    final completedIds = _incidents.completedIds;
    return LogbookSummary(
      replaysDone: replaysDone,
      replaysTotal: _incidents.totalCount,
      lessonsDone: lessonsDone,
      lessonsTotal: _lessons.totalCount,
      achievements: [
        for (final achievement in dummyAchievements)
          AchievementEntry(
            achievement: achievement,
            earned: earned[achievement.kind] ?? false,
          ),
      ],
      hangar: [
        for (final aircraft in dummyHangar)
          HangarEntry(
            aircraft: aircraft,
            unlocked: completedIds.contains(aircraft.unlockedByIncidentId),
            unlockHint: _hintFor(aircraft),
          ),
      ],
    );
  }

  String _hintFor(Aircraft aircraft) {
    final incident = _incidents.findById(aircraft.unlockedByIncidentId);
    return incident == null ? 'Complete a replay' : 'Complete ${incident.name}';
  }
}
