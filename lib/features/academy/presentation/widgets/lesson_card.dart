import 'package:flutter/material.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/academy/data/models/lesson.dart';
import 'package:hold_short/features/academy/data/models/lesson_entry.dart';
import 'package:hold_short/l10n/app_strings.dart';

IconData lessonIcon(LessonTopic topic) {
  switch (topic) {
    case LessonTopic.sequencing:
      return Icons.double_arrow_rounded;
    case LessonTopic.separation:
      return Icons.unfold_more_rounded;
    case LessonTopic.holding:
      return Icons.autorenew_rounded;
    case LessonTopic.taxi:
      return Icons.route_outlined;
    case LessonTopic.readback:
      return Icons.record_voice_over_outlined;
  }
}

/// One lesson in the ATC Academy list (completed / in progress / available).
class LessonCard extends StatelessWidget {
  const LessonCard({super.key, required this.entry, required this.onTap});

  final LessonEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final lesson = entry.lesson;
    final inProgress = entry.status == LessonStatus.inProgress;
    final accent = inProgress ? p.amberText : p.cyan;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      borderColor: inProgress ? p.amber : p.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                lesson.numberLabel,
                style: t.caption.copyWith(
                  color: inProgress ? p.amberText : p.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 12),
              Icon(lessonIcon(lesson.topic), size: 22, color: accent),
              const SizedBox(width: 10),
              Expanded(child: Text(AppStrings.lessonTitle(lesson.id, lesson.title), style: t.itemTitle)),
            ],
          ),
          const SizedBox(height: 10),
          Text(AppStrings.lessonSummary(lesson.id, lesson.summary), style: t.small),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: Text(AppStrings.lessonLevelDuration(lesson.level, lesson.durationMinutes), style: t.caption)),
              _StatusLabel(entry: entry),
            ],
          ),
          if (inProgress) ...[
            const SizedBox(height: 10),
            AppProgressBar(value: entry.progress, color: p.amber, height: 3),
          ],
        ],
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.entry});

  final LessonEntry entry;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    final IconData icon;
    final String label;
    final Color color;
    switch (entry.status) {
      case LessonStatus.completed:
        icon = Icons.check_circle_outline;
        label = AppStrings.completed;
        color = p.cyan;
      case LessonStatus.inProgress:
        icon = Icons.slow_motion_video_outlined;
        label = '${AppStrings.inProgress} · ${(entry.progress * 100).round()}%';
        color = p.amberText;
      case LessonStatus.available:
        icon = Icons.play_circle_outline;
        label = AppStrings.available;
        color = p.textSecondary;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Text(label, style: context.text.caption.copyWith(color: color, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
