import 'package:equatable/equatable.dart';

/// Saved progress of an unfinished replay: the options confirmed so far.
class ReplayProgress extends Equatable {
  const ReplayProgress({required this.incidentId, required this.chosenOptionIds});

  final String incidentId;
  final List<String> chosenOptionIds;

  @override
  List<Object?> get props => [incidentId, chosenOptionIds];
}
