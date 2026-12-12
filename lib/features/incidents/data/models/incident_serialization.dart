import 'package:hold_short/features/incidents/data/models/decision.dart';
import 'package:hold_short/features/incidents/data/models/incident.dart';
import 'package:hold_short/features/incidents/data/models/incident_debrief.dart';
import 'package:hold_short/features/incidents/data/models/incident_enums.dart';

/// JSON conversion shared by the public catalogue and admin incident editor.
class IncidentJson {
  static Map<String, dynamic> toJson(Incident incident) => {
        'id': incident.id,
        'name': incident.name,
        'year': incident.year,
        'location': incident.location,
        'category': incident.category.name,
        'event_category': incident.eventCategory,
        'aircraft': incident.aircraft,
        'region': incident.region,
        'weather': incident.weather,
        'duration_minutes': incident.durationMinutes,
        'difficulty': incident.difficulty.name,
        'is_free': incident.isFree,
        'teaser': incident.teaser,
        'role': incident.role,
        'role_task': incident.roleTask,
        'moment_title': incident.momentTitle,
        'moment_summary': incident.momentSummary,
        'situation': incident.situation,
        'briefing_note': incident.briefingNote,
        'decisions': incident.decisions.map(_decisionToJson).toList(),
        'debrief': _debriefToJson(incident.debrief),
      };

  static Incident fromJson(Map<String, dynamic> json) {
    IncidentCategory categoryOf(String? name) => IncidentCategory.values.firstWhere(
          (value) => value.name == name,
          orElse: () => IncidentCategory.mechanical,
        );
    IncidentDifficulty difficultyOf(String? name) => IncidentDifficulty.values.firstWhere(
          (value) => value.name == name,
          orElse: () => IncidentDifficulty.intermediate,
        );

    final rawDecisions = json['decisions'];
    final rawDebrief = json['debrief'];
    if (rawDecisions is! List || rawDebrief is! Map<String, dynamic>) {
      throw const FormatException('Incident content is incomplete.');
    }
    return Incident(
      id: _requiredString(json, 'id'),
      name: _requiredString(json, 'name'),
      year: _requiredInt(json, 'year'),
      location: _requiredString(json, 'location'),
      category: categoryOf(json['category'] as String?),
      eventCategory: _requiredString(json, 'event_category'),
      aircraft: _requiredString(json, 'aircraft'),
      region: _requiredString(json, 'region'),
      weather: _requiredString(json, 'weather'),
      durationMinutes: _requiredInt(json, 'duration_minutes'),
      difficulty: difficultyOf(json['difficulty'] as String?),
      isFree: json['is_free'] == true,
      teaser: _requiredString(json, 'teaser'),
      role: _requiredString(json, 'role'),
      roleTask: _requiredString(json, 'role_task'),
      momentTitle: _requiredString(json, 'moment_title'),
      momentSummary: _requiredString(json, 'moment_summary'),
      situation: _requiredString(json, 'situation'),
      briefingNote: _requiredString(json, 'briefing_note'),
      decisions: rawDecisions.map((item) {
        if (item is! Map<String, dynamic>) throw const FormatException('Invalid decision.');
        return _decisionFromJson(item);
      }).toList(),
      debrief: _debriefFromJson(rawDebrief),
    );
  }
}

extension IncidentSerialization on Incident {
  Map<String, dynamic> toJson() => IncidentJson.toJson(this);
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) throw FormatException('Missing $key.');
  return value;
}

int _requiredInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! num) throw FormatException('Missing $key.');
  return value.toInt();
}

Map<String, dynamic> _decisionToJson(Decision decision) => {
      'id': decision.id,
      'time_label': decision.timeLabel,
      'situation': decision.situation,
      'question': decision.question,
      'options': decision.options.map((option) => {
            'id': option.id,
            'text': option.text,
            'consequence': option.consequence,
            'why_it_matters': option.whyItMatters,
          }).toList(),
    };

Decision _decisionFromJson(Map<String, dynamic> json) {
  final rawOptions = json['options'];
  if (rawOptions is! List) throw const FormatException('Decision options are missing.');
  return Decision(
    id: _requiredString(json, 'id'),
    timeLabel: _requiredString(json, 'time_label'),
    situation: _requiredString(json, 'situation'),
    question: _requiredString(json, 'question'),
    options: rawOptions.map((item) {
      if (item is! Map<String, dynamic>) throw const FormatException('Invalid option.');
      return DecisionOption(
        id: _requiredString(item, 'id'),
        text: _requiredString(item, 'text'),
        consequence: _requiredString(item, 'consequence'),
        whyItMatters: _requiredString(item, 'why_it_matters'),
      );
    }).toList(),
  );
}

Map<String, dynamic> _debriefToJson(IncidentDebrief debrief) => {
      'outcome_title': debrief.outcomeTitle,
      'outcome_summary': debrief.outcomeSummary,
      'source': debrief.source,
      'factors': debrief.factors.map((factor) => {
            'title': factor.title,
            'description': factor.description,
          }).toList(),
      'lessons': debrief.lessons,
    };

IncidentDebrief _debriefFromJson(Map<String, dynamic> json) {
  final rawFactors = json['factors'];
  final rawLessons = json['lessons'];
  if (rawFactors is! List || rawLessons is! List) throw const FormatException('Debrief details are missing.');
  return IncidentDebrief(
    outcomeTitle: _requiredString(json, 'outcome_title'),
    outcomeSummary: _requiredString(json, 'outcome_summary'),
    source: _requiredString(json, 'source'),
    factors: rawFactors.map((item) {
      if (item is! Map<String, dynamic>) throw const FormatException('Invalid contributing factor.');
      return ContributingFactor(
        title: _requiredString(item, 'title'),
        description: _requiredString(item, 'description'),
      );
    }).toList(),
    lessons: rawLessons.whereType<String>().toList(),
  );
}
