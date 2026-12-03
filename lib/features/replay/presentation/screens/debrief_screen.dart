import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/replay/logic/replay_cubit.dart';
import 'package:hold_short/features/replay/presentation/widgets/decision_timeline.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// UI-07 Debrief: historical outcome, the learner's simulated path,
/// contributing factors and lessons learned.
class DebriefScreen extends StatelessWidget {
  const DebriefScreen({super.key, required this.state});

  final ReplayState state;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final incident = state.incident;
    if (incident == null) return const SizedBox.shrink();
    final debrief = incident.debrief;
    final cubit = context.read<ReplayCubit>();

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 16, AppSpacing.screen, 24),
            children: [
              Text(AppStrings.incidentDebrief, style: t.screenTitle),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: Text(incident.name, style: t.bodyLarge)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: p.elevated,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_outline, size: 18, color: p.cyan),
                        const SizedBox(width: 6),
                        Text(AppStrings.replayComplete, style: t.caption.copyWith(color: p.cyan)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              AppCard(
                color: p.elevated,
                radius: 20,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel(AppStrings.historicalOutcome),
                    const SizedBox(height: 10),
                    Text(debrief.outcomeTitle, style: t.cardTitle.copyWith(fontSize: 26)),
                    const SizedBox(height: 12),
                    Text(debrief.outcomeSummary, style: t.body),
                    const SizedBox(height: 22),
                    Text(
                      debrief.source.toUpperCase(),
                      style: t.caption.copyWith(fontSize: 11, letterSpacing: 0.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              Text(AppStrings.yourDecisions, style: t.sectionTitle),
              const SizedBox(height: 6),
              SectionLabel(AppStrings.simulatedPath, color: p.amberText),
              const SizedBox(height: 4),
              Text(AppStrings.notHistoricalSequence, style: t.small),
              const SizedBox(height: 18),
              DecisionTimeline(texts: state.chosenTexts),
              const SizedBox(height: 30),
              Text(AppStrings.contributingFactors, style: t.sectionTitle),
              const SizedBox(height: 14),
              for (final factor in debrief.factors)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(color: p.cyan, shape: BoxShape.circle),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              factor.title,
                              style: t.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(factor.description, style: t.small),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              Text(AppStrings.lessonsLearned, style: t.sectionTitle),
              const SizedBox(height: 14),
              for (final lesson in debrief.lessons)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check_circle_outline, size: 18, color: p.amberText),
                      const SizedBox(width: 12),
                      Expanded(child: Text(lesson, style: t.body)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        BottomActionBar(
          child: PrimaryButton(
            label: AppStrings.completeReplay,
            onPressed: cubit.completeReplay,
          ),
        ),
      ],
    );
  }
}
