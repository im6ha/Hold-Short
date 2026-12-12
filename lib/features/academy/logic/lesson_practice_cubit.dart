import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/analytics/analytics_service.dart';
import 'package:hold_short/core/services/feedback_service.dart';
import 'package:hold_short/features/academy/data/lesson_repository.dart';
import 'package:hold_short/features/academy/data/models/lesson.dart';

part 'lesson_practice_state.dart';

/// One short practice session for a lesson. Progress is written to the
/// repository after every checked answer, so a lesson can be resumed.
class LessonPracticeCubit extends Cubit<LessonPracticeState> {
  LessonPracticeCubit(
    Lesson lesson,
    this._lessons,
    this._feedback, {
    AnalyticsService analytics = const AnalyticsService(),
  })  : _analytics = analytics,
        super(LessonPracticeState(lesson: lesson, questionIndex: _startIndex(lesson, _lessons)));

  final LessonRepository _lessons;
  final FeedbackService _feedback;
  final AnalyticsService _analytics;

  /// Resume where the learner stopped; restart from the top when complete.
  static int _startIndex(Lesson lesson, LessonRepository repository) {
    final answered = repository.answeredCount(lesson.id);
    return answered >= lesson.questions.length ? 0 : answered;
  }

  void selectAnswer(int index) {
    if (state.checked || state.selectedIndex == index) return;
    _feedback.selection();
    emit(state.copyWith(selectedIndex: index));
  }

  void checkAnswer() {
    if (state.checked || state.selectedIndex == null) return;
    _feedback.confirm();
    _lessons.recordProgress(state.lesson.id, state.questionIndex + 1);
    emit(state.copyWith(checked: true));
  }

  void next() {
    if (!state.checked) return;
    if (state.isLast) {
      _feedback.success();
      _analytics.logEvent('lesson_completed', parameters: {'lesson_id': state.lesson.id});
      emit(state.copyWith(finished: true));
    } else {
      emit(
        state.copyWith(
          questionIndex: state.questionIndex + 1,
          clearSelection: true,
          checked: false,
        ),
      );
    }
  }
}
