import 'dart:async';

import 'package:hold_short/core/config/app_config.dart';
import 'package:hold_short/features/academy/data/lesson_dummy_data.dart';
import 'package:hold_short/features/academy/data/models/lesson.dart';
import 'package:hold_short/features/academy/data/models/lesson_entry.dart';

/// Local, in-memory source of ATC Academy lessons and the learner's progress.
class LessonRepository {
  LessonRepository({
    List<Lesson>? lessons,
    Map<String, int>? progress,
    this.latency = AppConfig.simulatedLatency,
  })  : _lessons = List<Lesson>.of(lessons ?? dummyLessons),
        _answered = Map<String, int>.of(progress ?? dummyLessonProgress);

  final Duration latency;
  final List<Lesson> _lessons;
  final Map<String, int> _answered;

  final StreamController<void> _changes = StreamController<void>.broadcast();

  Stream<void> get changes => _changes.stream;

  Future<List<LessonEntry>> fetchLessons() async {
    await Future<void>.delayed(latency);
    return entries;
  }

  List<LessonEntry> get entries => [
        for (final lesson in _lessons)
          LessonEntry(lesson: lesson, answeredCount: _answered[lesson.id] ?? 0),
      ];

  Lesson? findById(String id) {
    for (final lesson in _lessons) {
      if (lesson.id == id) return lesson;
    }
    return null;
  }

  int answeredCount(String lessonId) => _answered[lessonId] ?? 0;

  int get totalCount => _lessons.length;

  int get completedCount => entries.where((e) => e.status == LessonStatus.completed).length;

  /// Records progress; never moves a lesson backwards.
  void recordProgress(String lessonId, int answeredCount) {
    final current = _answered[lessonId] ?? 0;
    if (answeredCount <= current) return;
    _answered[lessonId] = answeredCount;
    if (!_changes.isClosed) _changes.add(null);
  }

  void dispose() {
    _changes.close();
  }
}
