import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/router/app_routes.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/onboarding/data/onboarding_steps.dart';
import 'package:hold_short/features/onboarding/logic/onboarding_cubit.dart';
import 'package:hold_short/features/onboarding/presentation/widgets/onboarding_step_card.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// UI-01 Onboarding: explains the product and requires the disclaimer
/// acknowledgement before continuing to Home.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;

    return BlocConsumer<OnboardingCubit, OnboardingState>(
      listenWhen: (previous, current) => !previous.completed && current.completed,
      listener: (context, state) => context.go(AppRoutes.home),
      builder: (context, state) {
        final cubit = context.read<OnboardingCubit>();
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 16, AppSpacing.screen, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Align(
                          alignment: Alignment.centerRight,
                          child: AppLanguageSelector(),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.appNameUpper,
                                    style: t.screenTitle.copyWith(fontSize: 28, letterSpacing: 0.4),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    AppStrings.tagline,
                                    style: t.bodyLarge.copyWith(color: p.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                              decoration: BoxDecoration(
                                color: p.elevated,
                                borderRadius: BorderRadius.circular(AppRadius.pill),
                              ),
                              child: Text(
                                AppStrings.ageBadge,
                                style: t.itemTitle.copyWith(color: p.cyan),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const FlightPathIllustration(height: 110),
                        const SizedBox(height: 28),
                        Text(AppStrings.onboardingHeadline, style: t.headline),
                        const SizedBox(height: 14),
                        Text(
                          AppStrings.onboardingSubtitle,
                          style: t.bodyLarge.copyWith(color: p.textSecondary),
                        ),
                        const SizedBox(height: 24),
                        for (final step in onboardingSteps) ...[
                          OnboardingStepCard(step: step),
                          const SizedBox(height: 12),
                        ],
                        const SizedBox(height: 12),
                        const Divider(),
                        const SizedBox(height: 16),
                        SectionLabel(AppStrings.learnThroughExploration),
                        const SizedBox(height: 10),
                        Text(
                          AppStrings.onboardingDisclaimer,
                          style: t.bodyLarge.copyWith(color: p.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 8, AppSpacing.screen, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        checked: state.acknowledged,
                        child: Material(
                          color: p.elevated,
                          clipBehavior: Clip.antiAlias,
                          borderRadius: BorderRadius.circular(AppRadius.button),
                          child: InkWell(
                            onTap: cubit.toggleAcknowledged,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  AppCheckbox(checked: state.acknowledged),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      AppStrings.acknowledgeDisclaimer,
                                      style: t.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      PrimaryButton(
                        label: AppStrings.getStarted,
                        onPressed: state.acknowledged ? cubit.complete : null,
                      ),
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
