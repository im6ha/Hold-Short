import 'package:flutter/material.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/incidents/data/models/incident.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// "Featured incident" card on Home.
class HomeFeaturedCard extends StatelessWidget {
  const HomeFeaturedCard({super.key, required this.incident, required this.onTap});

  final Incident incident;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;

    return AppCard(
      color: p.elevated,
      padding: const EdgeInsets.all(20),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(AppStrings.featuredIncident),
                    const SizedBox(height: 10),
                    Text(incident.name, style: t.cardTitle),
                    const SizedBox(height: 6),
                    Text(incident.teaser, style: t.small),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 84,
                height: 84,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.card,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: const RunwayIllustration(),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '${incident.durationMinutes} ${AppStrings.minutesShort} · ${AppStrings.incidentDifficultyLabel(incident.difficulty.name)}',
            style: t.caption,
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.exploreIncident,
                  style: t.bodyMedium.copyWith(color: p.cyan, fontWeight: FontWeight.w600),
                ),
              ),
              Icon(Icons.arrow_forward, size: 20, color: p.cyan),
            ],
          ),
        ],
      ),
    );
  }
}
