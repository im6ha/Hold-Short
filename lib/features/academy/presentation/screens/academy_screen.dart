import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/academy/logic/academy_cubit.dart';
import 'package:hold_short/features/academy/presentation/widgets/lesson_card.dart';
import 'package:hold_short/features/academy/presentation/widgets/lesson_practice_sheet.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// UI-08 ATC Academy: short topic practice.
class AcademyScreen extends StatelessWidget {
  const AcademyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;

    return BlocBuilder<AcademyCubit, AcademyState>(
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 8, AppSpacing.screen, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppStrings.academyTitle, style: t.screenTitle),
                      const SizedBox(height: 4),
                      Text(
                        AppStrings.academySubtitle,
                        style: t.bodyLarge.copyWith(color: p.textSecondary),
                      ),
                    ],
                  ),
                ),
                const HeaderIconTile(icon: Icons.headphones_outlined),
              ],
            ),
            const SizedBox(height: 24),
            ..._content(context, state),
          ],
        );
      },
    );
  }

  List<Widget> _content(BuildContext context, AcademyState state) {
    final p = context.palette;
    final t = context.text;

    switch (state.status) {
      case AcademyStatus.loading:
        return const [SizedBox(height: 40), LoadingView()];
      case AcademyStatus.failure:
        return [
          ErrorView(
            message: state.errorMessage,
            onRetry: () => context.read<AcademyCubit>().load(),
          ),
        ];
      case AcademyStatus.loaded:
        break;
    }

    return [
      AppCard(
        color: p.elevated,
        radius: 20,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionLabel(AppStrings.academyProgress),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.academyLessonsProgress(state.completedCount, state.totalCount),
                    style: t.sectionTitle.copyWith(fontSize: 19),
                  ),
                ),
                Text(
                  '${state.progressPercent}%',
                  style: t.caption.copyWith(color: p.cyan, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 14),
            AppProgressBar(value: state.progress),
          ],
        ),
      ),
      const SizedBox(height: 28),
      Row(
        children: [
          Expanded(child: Text(AppStrings.yourLessons, style: t.sectionTitle)),
          Text(
            '${state.totalCount} ${AppStrings.shortExercises}'.toUpperCase(),
            style: t.caption.copyWith(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.6),
          ),
        ],
      ),
      const SizedBox(height: 14),
      for (final entry in state.entries)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: LessonCard(
            entry: entry,
            onTap: () => showLessonPracticeSheet(context, entry.lesson),
          ),
        ),
    ];
  }
}
