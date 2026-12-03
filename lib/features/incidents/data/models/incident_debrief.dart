import 'package:equatable/equatable.dart';

class ContributingFactor extends Equatable {
  const ContributingFactor({required this.title, required this.description});

  final String title;
  final String description;

  @override
  List<Object?> get props => [title, description];
}

/// Historical outcome and learning content shown after the last decision.
class IncidentDebrief extends Equatable {
  const IncidentDebrief({
    required this.outcomeTitle,
    required this.outcomeSummary,
    required this.source,
    required this.factors,
    required this.lessons,
  });

  final String outcomeTitle;
  final String outcomeSummary;
  final String source;
  final List<ContributingFactor> factors;
  final List<String> lessons;

  @override
  List<Object?> get props => [outcomeTitle, outcomeSummary, source];
}
