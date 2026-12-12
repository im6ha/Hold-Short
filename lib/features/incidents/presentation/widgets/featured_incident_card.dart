import 'package:flutter/material.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/incidents/data/models/incident_entry.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// The large "Featured incident" card at the top of the library.
class FeaturedIncidentCard extends StatelessWidget {
  const FeaturedIncidentCard({super.key, required this.entry, required this.onExplore});

  final IncidentEntry entry;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final incident = entry.incident;

    return AppCard(
      color: p.elevated,
      radius: 20,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: SectionLabel(AppStrings.featuredIncident)),
              incident.isFree
                  ? TagPill(label: AppStrings.free, background: p.card)
                  : TagPill(label: AppStrings.pro, color: p.amberText, background: p.card),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(incident.name, style: t.cardTitle.copyWith(fontSize: 24)),
                    const SizedBox(height: 6),
                    Text(incident.yearAndLocation, style: t.small),
                    const SizedBox(height: 14),
                    Text(incident.teaser, style: t.body),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 74,
                height: 80,
                decoration: BoxDecoration(
                  color: p.card,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: FlightPathIllustration(
                    height: 68,
                    showBaseline: false,
                    planeSize: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${AppStrings.incidentDifficultyLabel(incident.difficulty.name)}  ·  ${incident.durationMinutes} ${AppStrings.minutesShort}',
            style: t.small,
          ),
          const SizedBox(height: 16),
          PrimaryButton(label: AppStrings.exploreIncident, onPressed: onExplore),
        ],
      ),
    );
  }
}
