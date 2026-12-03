import 'package:flutter/material.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/features/incidents/data/models/incident_enums.dart';
import 'package:hold_short/features/incidents/data/models/incident_entry.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// Icon + label describing the learner's status for an incident.
class IncidentStatusRow extends StatelessWidget {
  const IncidentStatusRow({super.key, required this.entry});

  final IncidentEntry entry;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;

    final IconData icon;
    final String label;
    final Color color;

    if (entry.locked) {
      icon = Icons.lock_outline;
      label = AppStrings.proRequired;
      color = p.amberText;
    } else {
      switch (entry.status) {
        case IncidentStatus.completed:
          icon = Icons.check_circle_outline;
          label = AppStrings.completed;
          color = p.cyan;
        case IncidentStatus.inProgress:
          icon = Icons.slow_motion_video_outlined;
          label = '${AppStrings.inProgress} · ${entry.decisionsDone} of ${entry.totalDecisions}';
          color = p.amberText;
        case IncidentStatus.notStarted:
          icon = Icons.play_circle_outline;
          label = AppStrings.notStarted;
          color = p.textSecondary;
      }
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 22, color: color),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: t.bodyMedium.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
