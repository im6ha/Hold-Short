import 'package:hold_short/l10n/app_strings.dart';

/// Copy for the three "Brief / Decide / Debrief" cards.

enum OnboardingTone { cyan, amber }

class OnboardingStep {
  const OnboardingStep({
    required this.number,
    required this.title,
    required this.description,
    required this.tone,
  });

  final String number;
  final String title;
  final String description;
  final OnboardingTone tone;
}

List<OnboardingStep> get onboardingSteps => [
  OnboardingStep(
    number: '01',
    title: AppStrings.onboardingBrief,
    description: AppStrings.onboardingBriefDescription,
    tone: OnboardingTone.cyan,
  ),
  OnboardingStep(
    number: '02',
    title: AppStrings.onboardingDecide,
    description: AppStrings.onboardingDecideDescription,
    tone: OnboardingTone.amber,
  ),
  OnboardingStep(
    number: '03',
    title: AppStrings.onboardingDebrief,
    description: AppStrings.onboardingDebriefDescription,
    tone: OnboardingTone.cyan,
  ),
];
