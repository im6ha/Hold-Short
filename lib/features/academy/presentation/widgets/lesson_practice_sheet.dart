import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/services/feedback_service.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/academy/data/lesson_repository.dart';
import 'package:hold_short/features/academy/data/models/lesson.dart';
import 'package:hold_short/features/academy/logic/lesson_practice_cubit.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// Opens the short practice exercise for a lesson in a bottom sheet.
Future<void> showLessonPracticeSheet(BuildContext context, Lesson lesson) {
  final repository = context.read<LessonRepository>();
  final feedback = context.read<FeedbackService>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BlocProvider(
      create: (_) => LessonPracticeCubit(lesson, repository, feedback),
      child: const LessonPracticeSheet(),
    ),
  );
}

class LessonPracticeSheet extends StatelessWidget {
  const LessonPracticeSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LessonPracticeCubit, LessonPracticeState>(
      builder: (context, state) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 20, AppSpacing.screen, 24),
          child: state.finished ? _Completed(state: state) : _Question(state: state),
        );
      },
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({required this.state});

  final LessonPracticeState state;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final cubit = context.read<LessonPracticeCubit>();
    final question = state.question;
    final total = state.lesson.questions.length;
    final errorColor = Theme.of(context).colorScheme.error;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionLabel('${AppStrings.lessonLabel} ${state.lesson.numberLabel}'),
                  const SizedBox(height: 4),
                  Text(AppStrings.lessonTitle(state.lesson.id, state.lesson.title), style: t.sectionTitle),
                ],
              ),
            ),
            IconButton(
              tooltip: AppStrings.close,
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(Icons.close, color: p.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(AppStrings.questionProgress(state.questionIndex + 1, total), style: t.caption),
        const SizedBox(height: 8),
        AppProgressBar(value: (state.questionIndex + (state.checked ? 1 : 0)) / total, height: 4),
        const SizedBox(height: 20),
        Text(AppStrings.lessonPrompt(question.id, question.prompt), style: t.heading.copyWith(height: 1.35)),
        const SizedBox(height: 16),
        for (var i = 0; i < question.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _AnswerTile(
              text: AppStrings.lessonOption(question.id, i, question.options[i]),
              selected: state.selectedIndex == i,
              checked: state.checked,
              isCorrect: i == question.correctIndex,
              errorColor: errorColor,
              onTap: () => cubit.selectAnswer(i),
            ),
          ),
        if (state.checked) ...[
          const SizedBox(height: 6),
          AppCard(
            color: p.elevated,
            borderColor: state.isCorrect ? p.cyanTint : errorColor,
            radius: AppRadius.button,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.isCorrect ? AppStrings.correct : AppStrings.notQuite,
                  style: t.itemTitle.copyWith(color: state.isCorrect ? p.cyan : errorColor),
                ),
                const SizedBox(height: 6),
                Text(AppStrings.lessonExplanation(question.id, question.explanation), style: t.body),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        if (!state.checked)
          PrimaryButton(
            label: AppStrings.checkAnswer,
            onPressed: state.selectedIndex == null ? null : cubit.checkAnswer,
          )
        else
          PrimaryButton(
            label: state.isLast ? AppStrings.finishLesson : AppStrings.nextQuestion,
            onPressed: cubit.next,
          ),
      ],
    );
  }
}

class _AnswerTile extends StatelessWidget {
  const _AnswerTile({
    required this.text,
    required this.selected,
    required this.checked,
    required this.isCorrect,
    required this.errorColor,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final bool checked;
  final bool isCorrect;
  final Color errorColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    Color border = selected ? p.amber : p.border;
    Widget leading = AppRadioDot(selected: selected);
    if (checked) {
      if (isCorrect) {
        border = p.cyan;
        leading = Icon(Icons.check_circle, size: 24, color: p.cyan);
      } else if (selected) {
        border = errorColor;
        leading = Icon(Icons.cancel, size: 24, color: errorColor);
      } else {
        border = p.border;
      }
    }

    return AppCard(
      onTap: checked ? null : onTap,
      radius: AppRadius.button,
      color: selected || (checked && isCorrect) ? p.elevated : p.card,
      borderColor: border,
      borderWidth: border == p.border ? 1 : 1.5,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 14),
          Expanded(child: Text(text, style: context.text.bodyMedium)),
        ],
      ),
    );
  }
}

class _Completed extends StatelessWidget {
  const _Completed({required this.state});

  final LessonPracticeState state;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        Icon(Icons.check_circle_outline, size: 56, color: p.cyan),
        const SizedBox(height: 16),
        Text(AppStrings.lessonCompleteTitle, style: t.sectionTitle),
        const SizedBox(height: 6),
        Text(AppStrings.lessonTitle(state.lesson.id, state.lesson.title), style: t.small),
        const SizedBox(height: 12),
        Text(
          AppStrings.lessonCompleteBody,
          textAlign: TextAlign.center,
          style: t.body.copyWith(color: p.textSecondary),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: AppStrings.done,
          showArrow: false,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
