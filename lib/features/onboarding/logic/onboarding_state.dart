part of 'onboarding_cubit.dart';

class OnboardingState extends Equatable {
  const OnboardingState({this.acknowledged = false, this.completed = false});

  final bool acknowledged;
  final bool completed;

  OnboardingState copyWith({bool? acknowledged, bool? completed}) {
    return OnboardingState(
      acknowledged: acknowledged ?? this.acknowledged,
      completed: completed ?? this.completed,
    );
  }

  @override
  List<Object?> get props => [acknowledged, completed];
}
