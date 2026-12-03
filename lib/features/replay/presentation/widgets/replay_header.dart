import 'package:flutter/material.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/replay/logic/replay_cubit.dart';
import 'package:hold_short/features/replay/presentation/widgets/replay_stepper.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// Header shared by the Decision and Consequence screens: incident name,
/// position label, close button, stepper and "Decision 1 of 3 / T+00".
class ReplayHeader extends StatelessWidget {
  const ReplayHeader({super.key, required this.state, required this.onClose});

  final ReplayState state;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final incident = state.incident;
    if (incident == null) return const SizedBox.shrink();

    final position = state.decisionIndex + 1;
    final total = state.totalDecisions;
    final timeLabel = state.currentDecision?.timeLabel ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 8, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(incident.name, style: t.itemTitle),
                    const SizedBox(height: 3),
                    SectionLabel('${AppStrings.incidentReplayLabel} · $position / $total'),
                  ],
                ),
              ),
              IconButton(
                tooltip: AppStrings.closeReplayTooltip,
                onPressed: onClose,
                icon: Icon(Icons.close, color: p.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          child: ReplayStepper(total: total, current: state.decisionIndex),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Decision $position of $total',
                  style: t.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              Text(timeLabel, style: t.caption),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
