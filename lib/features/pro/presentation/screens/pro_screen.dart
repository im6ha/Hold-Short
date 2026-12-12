import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/pro/logic/pro_cubit.dart';
import 'package:hold_short/features/pro/presentation/widgets/price_card.dart';
import 'package:hold_short/l10n/app_strings.dart';

const List<IconData> _benefitIcons = [
  Icons.slow_motion_video_outlined,
  Icons.headphones_outlined,
  Icons.menu_book_outlined,
  Icons.download_outlined,
];

/// UI-10.1 Upgrade to Pro: benefits, price and purchase restoration.
/// Reached from Home, or by tapping a Pro-only incident.
class ProScreen extends StatelessWidget {
  const ProScreen({super.key});

  static String? _messageFor(ProEvent event) {
    switch (event) {
      case ProEvent.purchaseFailed:
        return AppStrings.purchaseFailed;
      case ProEvent.restored:
        return AppStrings.restoreDone;
      case ProEvent.nothingToRestore:
        return AppStrings.restoreNothing;
      case ProEvent.purchased:
      case ProEvent.none:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;

    return BlocConsumer<ProCubit, ProState>(
      listenWhen: (previous, current) => previous.eventId != current.eventId,
      listener: (context, state) {
        final message = _messageFor(state.event);
        if (message != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        }
      },
      builder: (context, state) {
        final cubit = context.read<ProCubit>();

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(8, 4, AppSpacing.screen, 24),
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: AppStrings.back,
                      onPressed: () => context.pop(),
                      icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: p.textPrimary),
                    ),
                    Text(
                      AppStrings.appNameUpper,
                      style: t.itemTitle.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.4),
                    ),
                    const SizedBox(width: 14),
                    TagPill(label: AppStrings.proBadge, color: p.amberText),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      FlightPathIllustration(color: p.amber, height: 110),
                      const SizedBox(height: 24),
                      Text(AppStrings.proHeadline, style: t.display),
                      const SizedBox(height: 16),
                      Text(
                        AppStrings.proSubtitle,
                        style: t.bodyLarge.copyWith(color: p.textSecondary),
                      ),
                      const SizedBox(height: 24),
                      for (var i = 0; i < AppStrings.proBenefits.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: Row(
                            children: [
                              Icon(_benefitIcons[i], size: 24, color: p.cyan),
                              const SizedBox(width: 16),
                              Expanded(child: Text(AppStrings.proBenefits[i], style: t.body)),
                            ],
                          ),
                        ),
                      const SizedBox(height: 14),
                      if (state.isPro)
                        _UnlockedCard(onContinue: () => context.pop())
                      else if (cubit.usesServerRole)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(AppStrings.proAssignedByAdmin, style: t.heading),
                                const SizedBox(height: 8),
                                Text(AppStrings.proContactToRequest, style: t.body.copyWith(color: p.textSecondary)),
                                const SizedBox(height: 16),
                                SecondaryButton(
                                  label: AppStrings.continueFree,
                                  onPressed: () => context.pop(),
                                ),
                              ],
                            ),
                          ),
                        )
                      else ...[
                        PriceCard(state: state),
                        const SizedBox(height: 14),
                        Center(
                          child: TextButton(
                            onPressed: state.isBusy ? null : cubit.restore,
                            style: TextButton.styleFrom(foregroundColor: p.cyan),
                            child: state.activity == ProActivity.restoring
                                ? SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: p.cyan),
                                  )
                                : Text(AppStrings.restorePurchase),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SecondaryButton(
                          label: AppStrings.continueFree,
                          onPressed: () => context.pop(),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _UnlockedCard extends StatelessWidget {
  const _UnlockedCard({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    return AppCard(
      color: p.elevated,
      borderColor: p.amberTint,
      radius: 20,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle_outline, size: 26, color: p.amberText),
              const SizedBox(width: 12),
              Expanded(child: Text(AppStrings.proUnlockedTitle, style: t.heading)),
            ],
          ),
          const SizedBox(height: 10),
          Text(AppStrings.proUnlockedBody, style: t.body.copyWith(color: p.textSecondary)),
          const SizedBox(height: 18),
          PrimaryButton(label: AppStrings.backToLearning, onPressed: onContinue),
        ],
      ),
    );
  }
}
