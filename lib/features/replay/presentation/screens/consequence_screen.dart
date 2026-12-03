import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/replay/logic/replay_cubit.dart';
import 'package:hold_short/features/replay/presentation/widgets/replay_header.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// UI-06 Consequence: explains the path the learner selected.
class ConsequenceScreen extends StatelessWidget {
  const ConsequenceScreen({super.key, required this.state, required this.onClose});

  final ReplayState state;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final chosen = state.chosenOption;
    if (chosen == null) return const SizedBox.shrink();
    final cubit = context.read<ReplayCubit>();

    return Column(
      children: [
        ReplayHeader(state: state, onClose: onClose),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCard(
                  radius: AppRadius.button,
                  borderColor: p.amberTint,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionLabel(AppStrings.yourDecision, color: p.amberText),
                      const SizedBox(height: 8),
                      Text(chosen.text, style: t.bodyLarge.copyWith(fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const SectionLabel(AppStrings.immediateConsequence),
                const SizedBox(height: 8),
                Text(AppStrings.whatHappensNext, style: t.question),
                const SizedBox(height: 16),
                Text(chosen.consequence, style: t.bodyLarge),
                const SizedBox(height: 28),
                AppCard(
                  color: p.elevated,
                  borderColor: p.cyanTint,
                  radius: AppRadius.button,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.whyThisMatters,
                        style: t.itemTitle.copyWith(color: p.cyan),
                      ),
                      const SizedBox(height: 8),
                      Text(chosen.whyItMatters, style: t.body),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const InfoNote(text: AppStrings.educationalNote),
              ],
            ),
          ),
        ),
        BottomActionBar(
          child: PrimaryButton(
            label: AppStrings.continueToNext,
            onPressed: cubit.continueFlow,
          ),
        ),
      ],
    );
  }
}
