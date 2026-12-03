import 'package:equatable/equatable.dart';

/// Topic of a lesson; the presentation layer maps it to an icon.
enum LessonTopic { sequencing, separation, holding, taxi, readback }

enum LessonStatus { available, inProgress, completed }

class LessonQuestion extends Equatable {
  const LessonQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  @override
  List<Object?> get props => [id];
}

class Lesson extends Equatable {
  const Lesson({
    required this.id,
    required this.number,
    required this.title,
    required this.summary,
    required this.level,
    required this.durationMinutes,
    required this.topic,
    required this.questions,
  });

  final String id;
  final int number;
  final String title;
  final String summary;
  final String level;
  final int durationMinutes;
  final LessonTopic topic;
  final List<LessonQuestion> questions;

  /// "01", "02"...
  String get numberLabel => number.toString().padLeft(2, '0');

  /// "Beginner · 4 min".
  String get levelAndDuration => '$level · $durationMinutes min';

  @override
  List<Object?> get props => [id];
}
