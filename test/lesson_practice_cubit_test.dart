import 'package:flutter_test/flutter_test.dart';
import 'package:hold_short/core/services/feedback_service.dart';
import 'package:hold_short/features/academy/data/lesson_repository.dart';
import 'package:hold_short/features/academy/data/models/lesson.dart';
import 'package:hold_short/features/academy/logic/lesson_practice_cubit.dart';

void main() {
  late LessonRepository repository;

  setUp(() => repository = LessonRepository(latency: Duration.zero));
  tearDown(() => repository.dispose());

  test('seed data matches the design: 2 of 5 lessons complete', () {
    expect(repository.totalCount, 5);
    expect(repository.completedCount, 2);
  });

  test('an in-progress lesson resumes at the next question and can be finished', () {
    final lesson = repository.findById('holding-patterns')!;
    final cubit = LessonPracticeCubit(lesson, repository, FeedbackService.silent());

    expect(cubit.state.questionIndex, 1);

    cubit.selectAnswer(lesson.questions[1].correctIndex);
    cubit.checkAnswer();
    expect(cubit.state.isCorrect, isTrue);
    expect(repository.answeredCount(lesson.id), 2);

    cubit.next();
    expect(cubit.state.finished, isTrue);
    expect(repository.completedCount, 3);
    cubit.close();
  });

  test('checking is impossible without a selection', () {
    final lesson = repository.findById('taxi-runway-awareness')!;
    final cubit = LessonPracticeCubit(lesson, repository, FeedbackService.silent());

    cubit.checkAnswer();

    expect(cubit.state.checked, isFalse);
    expect(repository.answeredCount(lesson.id), 0);
    cubit.close();
  });

  test('practicing a completed lesson restarts without losing progress', () {
    final lesson = repository.findById('traffic-sequencing')!;
    final cubit = LessonPracticeCubit(lesson, repository, FeedbackService.silent());

    expect(cubit.state.questionIndex, 0);
    cubit.selectAnswer(0);
    cubit.checkAnswer();

    expect(repository.answeredCount(lesson.id), lesson.questions.length);
    expect(
      repository.entries.firstWhere((e) => e.lesson.id == lesson.id).status,
      LessonStatus.completed,
    );
    cubit.close();
  });
}
