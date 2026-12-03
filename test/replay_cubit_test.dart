import 'package:flutter_test/flutter_test.dart';
import 'package:hold_short/core/services/feedback_service.dart';
import 'package:hold_short/features/incidents/data/incident_repository.dart';
import 'package:hold_short/features/incidents/data/models/incident_enums.dart';
import 'package:hold_short/features/replay/logic/replay_cubit.dart';

void main() {
  late IncidentRepository repository;
  late ReplayCubit cubit;

  setUp(() {
    repository = IncidentRepository(latency: Duration.zero);
    cubit = ReplayCubit(repository, FeedbackService.silent());
  });

  tearDown(() async {
    await cubit.close();
    repository.dispose();
  });

  test('a fresh replay starts at the first decision with nothing selected', () {
    cubit.start('ac759');

    expect(cubit.state.status, ReplayStatus.ready);
    expect(cubit.state.phase, ReplayPhase.decision);
    expect(cubit.state.decisionIndex, 0);
    expect(cubit.state.canConfirm, isFalse);
  });

  test('confirming a decision shows its consequence and saves progress', () {
    cubit.start('ac759');
    cubit.selectOption('ac759-1a');
    expect(cubit.state.canConfirm, isTrue);

    cubit.confirmDecision();

    expect(cubit.state.phase, ReplayPhase.consequence);
    expect(cubit.state.chosenOption?.id, 'ac759-1a');
    expect(repository.progressFor('ac759'), ['ac759-1a']);
    expect(repository.statusOf('ac759'), IncidentStatus.inProgress);
  });

  test('confirm does nothing until an option is selected', () {
    cubit.start('ac759');
    cubit.confirmDecision();

    expect(cubit.state.phase, ReplayPhase.decision);
    expect(repository.progressFor('ac759'), isEmpty);
  });

  test('walking through every decision reaches the debrief and completes', () {
    cubit.start('ac759');
    for (var i = 1; i <= 3; i++) {
      cubit.selectOption('ac759-${i}a');
      cubit.confirmDecision();
      cubit.continueFlow();
    }

    expect(cubit.state.phase, ReplayPhase.debrief);
    expect(cubit.state.chosenTexts.length, 3);

    cubit.completeReplay();

    expect(cubit.state.completed, isTrue);
    expect(repository.statusOf('ac759'), IncidentStatus.completed);
    expect(repository.progressFor('ac759'), isEmpty);
  });

  test('resuming continues after the saved decisions', () {
    // Seed data: US Airways 1549 has 2 of 5 decisions made.
    cubit.start('us1549', resume: true);

    expect(cubit.state.phase, ReplayPhase.decision);
    expect(cubit.state.decisionIndex, 2);
    expect(cubit.state.chosenOptionIds.length, 2);
    expect(cubit.state.totalDecisions, 5);
  });

  test('an unknown incident id is reported as not found', () {
    cubit.start('does-not-exist');
    expect(cubit.state.status, ReplayStatus.notFound);
  });
}
