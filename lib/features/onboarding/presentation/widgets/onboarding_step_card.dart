import 'package:flutter/material.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/onboarding/data/onboarding_steps.dart';

/// "01 BRIEF / 02 DECIDE / 03 DEBRIEF" card.
class OnboardingStepCard extends StatelessWidget {
  const OnboardingStepCard({super.key, required this.step});

  final OnboardingStep step;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final tone = step.tone == OnboardingTone.amber ? p.amberText : p.cyan;
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.elevated,
              borderRadius: BorderRadius.circular(AppRadius.tile),
            ),
            child: Text(step.number, style: context.text.itemTitle.copyWith(color: tone)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionLabel(step.title, color: tone),
                const SizedBox(height: 4),
                Text(step.description, style: context.text.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
