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

const List<OnboardingStep> onboardingSteps = [
  OnboardingStep(
    number: '01',
    title: 'Brief',
    description: 'Understand the situation, aircraft and your assigned role.',
    tone: OnboardingTone.cyan,
  ),
  OnboardingStep(
    number: '02',
    title: 'Decide',
    description: 'Make decisions at important moments during an incident.',
    tone: OnboardingTone.amber,
  ),
  OnboardingStep(
    number: '03',
    title: 'Debrief',
    description: 'Discover the historical outcome and lessons learned.',
    tone: OnboardingTone.cyan,
  ),
];
