import 'package:flutter/material.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/incidents/data/models/incident_entry.dart';
import 'package:hold_short/features/incidents/presentation/widgets/incident_status_row.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// One row of the "All incidents" list.
class IncidentCard extends StatelessWidget {
  const IncidentCard({super.key, required this.entry, required this.onTap});

  final IncidentEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final incident = entry.incident;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(incident.name, style: t.itemTitle)),
              const SizedBox(width: 8),
              incident.isFree
                  ? TagPill(label: AppStrings.free)
                  : TagPill(label: AppStrings.pro, color: p.amberText),
            ],
          ),
          const SizedBox(height: 6),
          Text('${incident.year} · ${AppStrings.incidentCategoryLabel(incident.category.name)}', style: t.small),
          const SizedBox(height: 4),
          Text('${AppStrings.incidentDifficultyLabel(incident.difficulty.name)} · ${incident.durationMinutes} ${AppStrings.minutesShort}', style: t.small),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: IncidentStatusRow(entry: entry),
                ),
              ),
              Icon(Icons.chevron_right, size: 24, color: p.cyan),
            ],
          ),
        ],
      ),
    );
  }
}
