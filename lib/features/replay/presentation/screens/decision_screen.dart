import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/replay/logic/replay_cubit.dart';
import 'package:hold_short/features/replay/presentation/widgets/option_tile.dart';
import 'package:hold_short/features/replay/presentation/widgets/replay_header.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// UI-05 Decision: the situation, the question and selectable answers.
class DecisionScreen extends StatelessWidget {
  const DecisionScreen({super.key, required this.state, required this.onClose});

  final ReplayState state;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final decision = state.currentDecision;
    if (decision == null) return const SizedBox.shrink();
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
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionLabel(AppStrings.theSituation),
                      const SizedBox(height: 8),
                      Text(decision.situation, style: t.body),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Text(decision.question, style: t.question),
                const SizedBox(height: 22),
                for (final option in decision.options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: OptionTile(
                      text: option.text,
                      selected: state.selectedOptionId == option.id,
                      onTap: () => cubit.selectOption(option.id),
                    ),
                  ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 20, color: p.textSecondary),
                    const SizedBox(width: 10),
                    Expanded(child: Text(AppStrings.decisionHint, style: t.small)),
                  ],
                ),
              ],
            ),
          ),
        ),
        BottomActionBar(
          child: PrimaryButton(
            label: AppStrings.confirmDecision,
            onPressed: state.canConfirm ? cubit.confirmDecision : null,
          ),
        ),
      ],
    );
  }
}
