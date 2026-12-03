import 'package:equatable/equatable.dart';
import 'package:hold_short/features/academy/data/models/lesson.dart';

/// A [Lesson] together with how many of its exercises were answered.
class LessonEntry extends Equatable {
  const LessonEntry({required this.lesson, required this.answeredCount});

  final Lesson lesson;
  final int answeredCount;

  int get total => lesson.questions.length;

  double get progress => total == 0 ? 0 : (answeredCount / total).clamp(0.0, 1.0).toDouble();

  LessonStatus get status {
    if (answeredCount >= total && total > 0) return LessonStatus.completed;
    if (answeredCount > 0) return LessonStatus.inProgress;
    return LessonStatus.available;
  }

  @override
  List<Object?> get props => [lesson, answeredCount];
}
