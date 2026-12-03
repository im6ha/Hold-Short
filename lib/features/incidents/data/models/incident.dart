import 'package:equatable/equatable.dart';
import 'package:hold_short/features/incidents/data/models/decision.dart';
import 'package:hold_short/features/incidents/data/models/incident_debrief.dart';
import 'package:hold_short/features/incidents/data/models/incident_enums.dart';

class Incident extends Equatable {
  const Incident({
    required this.id,
    required this.name,
    required this.year,
    required this.location,
    required this.category,
    required this.eventCategory,
    required this.aircraft,
    required this.region,
    required this.weather,
    required this.durationMinutes,
    required this.difficulty,
    required this.isFree,
    required this.teaser,
    required this.role,
    required this.roleTask,
    required this.momentTitle,
    required this.momentSummary,
    required this.situation,
    required this.briefingNote,
    required this.decisions,
    required this.debrief,
  });

  final String id;
  final String name;
  final int year;

  /// Short place name, e.g. "Gimli, Canada".
  final String location;

  /// Library filter category.
  final IncidentCategory category;

  /// Briefing wording, e.g. "Fuel emergency".
  final String eventCategory;
  final String aircraft;

  /// Region shown on the briefing, e.g. "Manitoba, Canada".
  final String region;
  final String weather;
  final int durationMinutes;
  final IncidentDifficulty difficulty;
  final bool isFree;
  final String teaser;
  final String role;
  final String roleTask;
  final String momentTitle;
  final String momentSummary;
  final String situation;
  final String briefingNote;
  final List<Decision> decisions;
  final IncidentDebrief debrief;

  /// "Gimli, Canada · 1983" (briefing header).
  String get locationAndYear => '$location · $year';

  /// "1983 · Gimli, Canada" (featured card).
  String get yearAndLocation => '$year · $location';

  /// "2010 · Mechanical" (library list).
  String get yearAndCategory => '$year · ${category.label}';

  /// "Advanced · 15 min".
  String get difficultyAndDuration => '${difficulty.label} · $durationMinutes min';

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final haystack = [
      name,
      aircraft,
      location,
      region,
      eventCategory,
      category.label,
      '$year',
    ].join(' ').toLowerCase();
    return haystack.contains(q);
  }

  @override
  List<Object?> get props => [id];
}
