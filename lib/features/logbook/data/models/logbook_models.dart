import 'package:equatable/equatable.dart';

enum AchievementKind { firstReplay, firstDebrief, atcBeginner }

class Achievement extends Equatable {
  const Achievement({required this.kind, required this.title});

  final AchievementKind kind;
  final String title;

  @override
  List<Object?> get props => [kind];
}

class Aircraft extends Equatable {
  const Aircraft({
    required this.id,
    required this.name,
    required this.description,
    required this.unlockedByIncidentId,
  });

  final String id;
  final String name;
  final String description;

  /// Completing this incident replay adds the aircraft to the hangar.
  final String unlockedByIncidentId;

  @override
  List<Object?> get props => [id];
}

class AchievementEntry extends Equatable {
  const AchievementEntry({required this.achievement, required this.earned});

  final Achievement achievement;
  final bool earned;

  @override
  List<Object?> get props => [achievement, earned];
}

class HangarEntry extends Equatable {
  const HangarEntry({
    required this.aircraft,
    required this.unlocked,
    required this.unlockHint,
  });

  final Aircraft aircraft;
  final bool unlocked;

  /// e.g. "Complete US Airways 1549".
  final String unlockHint;

  @override
  List<Object?> get props => [aircraft, unlocked];
}

/// Everything the Pilot Logbook screen displays.
class LogbookSummary extends Equatable {
  const LogbookSummary({
    required this.replaysDone,
    required this.replaysTotal,
    required this.lessonsDone,
    required this.lessonsTotal,
    required this.achievements,
    required this.hangar,
  });

  final int replaysDone;
  final int replaysTotal;
  final int lessonsDone;
  final int lessonsTotal;
  final List<AchievementEntry> achievements;
  final List<HangarEntry> hangar;

  int get activitiesDone => replaysDone + lessonsDone;
  int get activitiesTotal => replaysTotal + lessonsTotal;

  double get progress => activitiesTotal == 0 ? 0 : activitiesDone / activitiesTotal;

  int get progressPercent => (progress * 100).round();

  int get collectedCount => hangar.where((h) => h.unlocked).length;

  @override
  List<Object?> get props => [
        replaysDone,
        replaysTotal,
        lessonsDone,
        lessonsTotal,
        achievements,
        hangar,
      ];
}
