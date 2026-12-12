import 'package:flutter/material.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/logbook/data/models/logbook_models.dart';
import 'package:hold_short/l10n/app_strings.dart';

IconData achievementIcon(AchievementKind kind) {
  switch (kind) {
    case AchievementKind.firstReplay:
      return Icons.play_circle_outline;
    case AchievementKind.firstDebrief:
      return Icons.menu_book_outlined;
    case AchievementKind.atcBeginner:
      return Icons.headphones_outlined;
  }
}

/// Milestone tile ("First Replay - Earned").
class AchievementTile extends StatelessWidget {
  const AchievementTile({super.key, required this.entry});

  final AchievementEntry entry;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final earned = entry.earned;
    final isAmber = entry.achievement.kind == AchievementKind.firstReplay;
    final iconColor = earned ? (isAmber ? p.amberText : p.cyan) : p.textSecondary;

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(achievementIcon(entry.achievement.kind), size: 30, color: iconColor),
          const SizedBox(height: 12),
          Text(
            AppStrings.achievementTitle(entry.achievement.kind.name),
            textAlign: TextAlign.center,
            style: t.bodyMedium.copyWith(
              fontSize: 13,
              color: earned ? p.textPrimary : p.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            earned ? AppStrings.earned : AppStrings.locked,
            style: t.caption.copyWith(color: earned ? p.cyan : p.textSecondary),
          ),
        ],
      ),
    );
  }
}
