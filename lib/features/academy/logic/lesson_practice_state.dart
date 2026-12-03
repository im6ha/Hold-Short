part of 'lesson_practice_cubit.dart';

class LessonPracticeState extends Equatable {
  const LessonPracticeState({
    required this.lesson,
    this.questionIndex = 0,
    this.selectedIndex,
    this.checked = false,
    this.finished = false,
  });

  final Lesson lesson;
  final int questionIndex;
  final int? selectedIndex;

  /// True after "Check Answer": the result and explanation are visible.
  final bool checked;
  final bool finished;

  LessonQuestion get question => lesson.questions[questionIndex];

  bool get isLast => questionIndex >= lesson.questions.length - 1;

  bool get isCorrect => selectedIndex == question.correctIndex;

  LessonPracticeState copyWith({
    int? questionIndex,
    int? selectedIndex,
    bool clearSelection = false,
    bool? checked,
    bool? finished,
  }) {
    return LessonPracticeState(
      lesson: lesson,
      questionIndex: questionIndex ?? this.questionIndex,
      selectedIndex: clearSelection ? null : (selectedIndex ?? this.selectedIndex),
      checked: checked ?? this.checked,
      finished: finished ?? this.finished,
    );
  }

  @override
  List<Object?> get props => [lesson, questionIndex, selectedIndex, checked, finished];
}
