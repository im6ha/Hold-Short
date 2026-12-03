import 'package:hold_short/features/logbook/data/models/logbook_models.dart';

const List<Achievement> dummyAchievements = [
  Achievement(kind: AchievementKind.firstReplay, title: 'First Replay'),
  Achievement(kind: AchievementKind.firstDebrief, title: 'First Debrief'),
  Achievement(kind: AchievementKind.atcBeginner, title: 'ATC Beginner'),
];

const List<Aircraft> dummyHangar = [
  Aircraft(
    id: 'b767',
    name: 'Boeing 767',
    description: 'Twin-engine widebody jet.',
    unlockedByIncidentId: 'ac143',
  ),
  Aircraft(
    id: 'a380',
    name: 'Airbus A380',
    description: 'Four-engine widebody jet.',
    unlockedByIncidentId: 'qf32',
  ),
  Aircraft(
    id: 'a320',
    name: 'Airbus A320',
    description: 'Twin-engine narrowbody jet.',
    unlockedByIncidentId: 'us1549',
  ),
  Aircraft(
    id: 'b747',
    name: 'Boeing 747',
    description: 'Four-engine widebody jet.',
    unlockedByIncidentId: 'ba9',
  ),
];
