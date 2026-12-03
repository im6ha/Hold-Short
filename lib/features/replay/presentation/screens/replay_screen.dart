import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hold_short/core/router/app_routes.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/features/replay/logic/replay_cubit.dart';
import 'package:hold_short/features/replay/presentation/screens/consequence_screen.dart';
import 'package:hold_short/features/replay/presentation/screens/debrief_screen.dart';
import 'package:hold_short/features/replay/presentation/screens/decision_screen.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// Host for the replay flow (UI-05 Decision, UI-06 Consequence, UI-07 Debrief).
/// Leaving mid-replay asks for confirmation; progress is already saved.
class ReplayScreen extends StatelessWidget {
  const ReplayScreen({super.key});

  Future<void> _confirmExit(BuildContext context) async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => const _LeaveReplayDialog(),
    );
    if (leave == true && context.mounted) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.home);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReplayCubit, ReplayState>(
      listenWhen: (previous, current) => !previous.completed && current.completed,
      // UI-07 "Complete Replay" -> UI-09 Logbook
      listener: (context, state) => context.go(AppRoutes.logbook),
      builder: (context, state) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) _confirmExit(context);
          },
          child: Scaffold(
            body: SafeArea(child: _buildBody(context, state)),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, ReplayState state) {
    switch (state.status) {
      case ReplayStatus.loading:
        return const LoadingView();
      case ReplayStatus.notFound:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(AppStrings.incidentNotFound, style: context.text.body),
              TextButton(
                onPressed: () => context.go(AppRoutes.home),
                child: const Text(AppStrings.back),
              ),
            ],
          ),
        );
      case ReplayStatus.ready:
        break;
    }

    switch (state.phase) {
      case ReplayPhase.decision:
        return DecisionScreen(
          key: ValueKey('decision-${state.decisionIndex}'),
          state: state,
          onClose: () => _confirmExit(context),
        );
      case ReplayPhase.consequence:
        return ConsequenceScreen(
          key: ValueKey('consequence-${state.decisionIndex}'),
          state: state,
          onClose: () => _confirmExit(context),
        );
      case ReplayPhase.debrief:
        return DebriefScreen(state: state);
    }
  }
}

class _LeaveReplayDialog extends StatelessWidget {
  const _LeaveReplayDialog();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AlertDialog(
      backgroundColor: p.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: p.border),
      ),
      title: Text(AppStrings.leaveReplayTitle, style: context.text.heading),
      content: Text(AppStrings.leaveReplayBody, style: context.text.body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(foregroundColor: p.textSecondary),
          child: const Text(AppStrings.stay),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: p.amberText),
          child: const Text(AppStrings.leave),
        ),
      ],
    );
  }
}
