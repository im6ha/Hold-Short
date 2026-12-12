import 'package:flutter/material.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/logbook/data/models/logbook_models.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// Hangar card: unlocked aircraft are shown in colour, locked ones dimmed.
class AircraftCard extends StatelessWidget {
  const AircraftCard({super.key, required this.entry});

  final HangarEntry entry;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final unlocked = entry.unlocked;
    final tint = unlocked ? p.cyan : p.textSecondary;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 56,
            width: double.infinity,
            decoration: BoxDecoration(
              color: p.elevated,
              borderRadius: BorderRadius.circular(AppRadius.tile),
            ),
            child: Icon(Icons.flight, size: 32, color: tint),
          ),
          const SizedBox(height: 14),
          Text(
            entry.aircraft.name,
            style: t.itemTitle.copyWith(color: unlocked ? p.textPrimary : p.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(AppStrings.aircraftDescription(entry.aircraft.id, entry.aircraft.description), style: t.small),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(unlocked ? Icons.check_circle_outline : Icons.lock_outline, size: 20, color: tint),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  unlocked ? AppStrings.unlocked : AppStrings.aircraftUnlockHint(entry.unlockHint),
                  style: t.bodyMedium.copyWith(color: tint, fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
