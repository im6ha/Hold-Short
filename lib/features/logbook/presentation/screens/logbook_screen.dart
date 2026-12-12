import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/logbook/data/models/logbook_models.dart';
import 'package:hold_short/features/logbook/logic/logbook_cubit.dart';
import 'package:hold_short/features/logbook/presentation/widgets/achievement_tile.dart';
import 'package:hold_short/features/logbook/presentation/widgets/aircraft_card.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// UI-09 Logbook: makes progress visible.
class LogbookScreen extends StatelessWidget {
  const LogbookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;

    return BlocBuilder<LogbookCubit, LogbookState>(
      builder: (context, state) {
        final summary = state.summary;
        return ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 8, AppSpacing.screen, 24),
          children: [
            Text(AppStrings.logbookTitle, style: t.screenTitle),
            const SizedBox(height: 4),
            Text(
              AppStrings.logbookSubtitle,
              style: t.bodyLarge.copyWith(color: p.textSecondary),
            ),
            const SizedBox(height: 24),
            if (state.status == LogbookStatus.loading) ...const [SizedBox(height: 40), LoadingView()],
            if (state.status == LogbookStatus.failure)
              ErrorView(
                message: state.errorMessage,
                onRetry: () => context.read<LogbookCubit>().load(),
              ),
            if (summary != null) ..._content(context, summary),
          ],
        );
      },
    );
  }

  List<Widget> _content(BuildContext context, LogbookSummary summary) {
    final p = context.palette;
    final t = context.text;

    return [
      AppCard(
        color: p.elevated,
        radius: 20,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _Stat(
                      done: summary.replaysDone,
                      total: summary.replaysTotal,
                      label: AppStrings.incidentRepliesComplete,
                    ),
                  ),
                  Container(
                    width: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                    color: p.border,
                  ),
                  Expanded(
                    child: _Stat(
                      done: summary.lessonsDone,
                      total: summary.lessonsTotal,
                      label: AppStrings.atcLessonsComplete,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: Text(AppStrings.learningProgress, style: t.bodyMedium)),
                Text(
                  '${summary.progressPercent}%',
                  style: t.bodyMedium.copyWith(color: p.cyan, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AppProgressBar(value: summary.progress),
            const SizedBox(height: 10),
            Text(
              AppStrings.learningActivitiesProgress(summary.activitiesDone, summary.activitiesTotal),
              style: t.caption,
            ),
          ],
        ),
      ),
      const SizedBox(height: 28),
      Text(AppStrings.learningAchievements, style: t.sectionTitle),
      const SizedBox(height: 4),
      Text(AppStrings.achievementsSubtitle, style: t.small),
      const SizedBox(height: 14),
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < summary.achievements.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(child: AchievementTile(entry: summary.achievements[i])),
            ],
          ],
        ),
      ),
      const SizedBox(height: 28),
      Row(
        children: [
          Expanded(child: Text(AppStrings.myHangar, style: t.sectionTitle)),
          Text(
            AppStrings.collectedAircraftProgress(summary.collectedCount, summary.hangar.length),
            style: t.caption.copyWith(
              color: p.cyan,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
      const SizedBox(height: 4),
      Text(AppStrings.hangarSubtitle, style: t.small),
      const SizedBox(height: 12),
      AppProgressBar(
        value: summary.hangar.isEmpty ? 0 : summary.collectedCount / summary.hangar.length,
      ),
      const SizedBox(height: 16),
      for (var i = 0; i < summary.hangar.length; i += 2)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: AircraftCard(entry: summary.hangar[i])),
                const SizedBox(width: 12),
                Expanded(
                  child: i + 1 < summary.hangar.length
                      ? AircraftCard(entry: summary.hangar[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
    ];
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.done, required this.total, required this.label});

  final int done;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('$done', style: t.display),
            const SizedBox(width: 6),
            Text('/ $total', style: t.bodyLarge.copyWith(color: p.textSecondary)),
          ],
        ),
        const SizedBox(height: 4),
        Text(label, style: t.caption),
      ],
    );
  }
}
