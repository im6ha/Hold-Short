import 'package:flutter/material.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/incidents/data/models/incident_entry.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// "Continue learning" card for the unfinished replay.
class ContinueLearningCard extends StatelessWidget {
  const ContinueLearningCard({super.key, required this.entry, required this.onContinue});

  final IncidentEntry entry;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final percent = (entry.progress * 100).round();

    return AppCard(
      color: p.elevated,
      borderColor: p.amberTint,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(AppStrings.continueLearning, color: p.amberText),
          const SizedBox(height: 10),
          Text(entry.incident.name, style: t.cardTitle),
          const SizedBox(height: 4),
          Text(
            '${entry.incident.eventCategory} · ${AppStrings.nextDecisionAwaits}',
            style: t.small,
          ),
          const SizedBox(height: 16),
          AppProgressBar(value: entry.progress, color: p.amber, height: 4),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${entry.decisionsDone} of ${entry.totalDecisions} decisions',
                  style: t.caption,
                ),
              ),
              Text(
                '$percent%',
                style: t.caption.copyWith(color: p.amberText, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 16),
          PrimaryButton(label: AppStrings.continueReplay, onPressed: onContinue),
        ],
      ),
    );
  }
}
