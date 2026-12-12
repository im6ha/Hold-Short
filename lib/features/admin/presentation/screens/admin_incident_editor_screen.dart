import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hold_short/l10n/app_strings.dart';
import 'package:hold_short/features/incidents/data/models/incident.dart';
import 'package:hold_short/features/incidents/data/models/incident_enums.dart';
import 'package:hold_short/features/incidents/data/models/incident_serialization.dart';

class AdminIncidentEditorScreen extends StatefulWidget {
  const AdminIncidentEditorScreen({super.key, this.incident});

  final Incident? incident;

  @override
  State<AdminIncidentEditorScreen> createState() => _AdminIncidentEditorScreenState();
}

class _AdminIncidentEditorScreenState extends State<AdminIncidentEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _fields = {};
  late final TextEditingController _decisions;
  late final TextEditingController _debrief;
  late IncidentCategory _category;
  late IncidentDifficulty _difficulty;
  late bool _isFree;

  bool get _editing => widget.incident != null;

  @override
  void initState() {
    super.initState();
    final json = widget.incident?.toJson() ?? <String, dynamic>{};
    const names = [
      'id', 'name', 'year', 'location', 'event_category', 'aircraft', 'region',
      'weather', 'duration_minutes', 'teaser', 'role', 'role_task',
      'moment_title', 'moment_summary', 'situation', 'briefing_note',
    ];
    const defaults = {
      'year': '2026',
      'duration_minutes': '12',
      'weather': 'Not specified',
      'role': 'Captain',
    };
    for (final name in names) {
      _fields[name] = TextEditingController(text: (json[name]?.toString() ?? defaults[name] ?? ''));
    }
    _category = widget.incident?.category ?? IncidentCategory.mechanical;
    _difficulty = widget.incident?.difficulty ?? IncidentDifficulty.intermediate;
    _isFree = widget.incident?.isFree ?? true;
    _decisions = TextEditingController(text: JsonEncoder.withIndent('  ').convert(
      json['decisions'] ?? [
        {
          'id': 'new-incident-1',
          'time_label': 'T+00 minutes',
          'situation': 'Describe the first decision point.',
          'question': 'What would you do first?',
          'options': [
            {'id': 'new-incident-1a', 'text': 'Choose the safer action.', 'consequence': 'Describe what happens next.', 'why_it_matters': 'Explain the safety principle.'},
            {'id': 'new-incident-1b', 'text': 'Choose the alternative action.', 'consequence': 'Describe the alternative outcome.', 'why_it_matters': 'Explain why this matters.'},
          ],
        },
      ],
    ));
    _debrief = TextEditingController(text: JsonEncoder.withIndent('  ').convert(
      json['debrief'] ?? {
        'outcome_title': 'Incident outcome',
        'outcome_summary': 'Describe the documented outcome.',
        'source': 'Add a credible source',
        'factors': [
          {'title': 'Contributing factor', 'description': 'Describe a contributing factor.'},
        ],
        'lessons': ['Add a key learning point.'],
      },
    ));
  }

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    _decisions.dispose();
    _debrief.dispose();
    super.dispose();
  }

  String _value(String key) => _fields[key]!.text.trim();

  String? _required(String? value) => value == null || value.trim().isEmpty ? AppStrings.adminRequired : null;

  Incident _buildIncident() {
    final decisions = jsonDecode(_decisions.text);
    final debrief = jsonDecode(_debrief.text);
    if (decisions is! List || debrief is! Map<String, dynamic>) {
      throw const FormatException('Decisions must be a JSON array and debrief must be a JSON object.');
    }
    return IncidentJson.fromJson({
      'id': _value('id'),
      'name': _value('name'),
      'year': int.parse(_value('year')),
      'location': _value('location'),
      'category': _category.name,
      'event_category': _value('event_category'),
      'aircraft': _value('aircraft'),
      'region': _value('region'),
      'weather': _value('weather'),
      'duration_minutes': int.parse(_value('duration_minutes')),
      'difficulty': _difficulty.name,
      'is_free': _isFree,
      'teaser': _value('teaser'),
      'role': _value('role'),
      'role_task': _value('role_task'),
      'moment_title': _value('moment_title'),
      'moment_summary': _value('moment_summary'),
      'situation': _value('situation'),
      'briefing_note': _value('briefing_note'),
      'decisions': decisions,
      'debrief': debrief,
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    try {
      Navigator.of(context).pop(_buildIncident());
    } on FormatException catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.adminInvalidIncidentData(error.message))));
    } on TypeError {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.adminJsonStructureError)));
    }
  }

  Widget _textField(String key, String label, {int lines = 1, TextInputType? keyboardType}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: _fields[key],
          validator: _required,
          keyboardType: keyboardType,
          maxLines: lines,
          readOnly: key == 'id' && _editing,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), alignLabelWithHint: lines > 1),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? AppStrings.adminEditIncident : AppStrings.adminAddIncident)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(AppStrings.adminIncidentDetails, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 14),
            _textField('id', AppStrings.adminUniqueId),
            _textField('name', AppStrings.adminIncidentName),
            Row(children: [
              Expanded(child: _textField('year', AppStrings.adminYear, keyboardType: TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(child: _textField('duration_minutes', AppStrings.adminDurationMin, keyboardType: TextInputType.number)),
            ]),
            _textField('location', AppStrings.adminLocation),
            _textField('region', AppStrings.adminRegion),
            _textField('aircraft', AppStrings.adminAircraft),
            _textField('event_category', AppStrings.adminEventCategory),
            _textField('weather', AppStrings.adminWeather),
            DropdownButtonFormField<IncidentCategory>(
              value: _category,
              decoration: InputDecoration(labelText: AppStrings.adminCategory, border: const OutlineInputBorder()),
              items: IncidentCategory.values.map((value) => DropdownMenuItem(value: value, child: Text(AppStrings.incidentCategoryLabel(value.name)))).toList(),
              onChanged: (value) => setState(() => _category = value ?? _category),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<IncidentDifficulty>(
              value: _difficulty,
              decoration: InputDecoration(labelText: AppStrings.adminDifficulty, border: const OutlineInputBorder()),
              items: IncidentDifficulty.values.map((value) => DropdownMenuItem(value: value, child: Text(AppStrings.incidentDifficultyLabel(value.name)))).toList(),
              onChanged: (value) => setState(() => _difficulty = value ?? _difficulty),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppStrings.adminFreeIncident),
              value: _isFree,
              onChanged: (value) => setState(() => _isFree = value),
            ),
            _textField('teaser', AppStrings.adminTeaser, lines: 3),
            _textField('role', AppStrings.adminLearnerRole),
            _textField('role_task', AppStrings.adminLearnerTask, lines: 2),
            _textField('moment_title', AppStrings.adminReplayMomentTitle),
            _textField('moment_summary', AppStrings.adminReplayMomentSummary),
            _textField('situation', AppStrings.adminBriefingSituation, lines: 3),
            _textField('briefing_note', AppStrings.adminBriefingNote, lines: 3),
            const SizedBox(height: 20),
            Text(AppStrings.adminDecisionSequenceJson, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(AppStrings.adminDecisionSequenceHelp),
            const SizedBox(height: 10),
            TextFormField(
              controller: _decisions,
              minLines: 12,
              maxLines: 24,
              validator: (value) {
                try { if (jsonDecode(value ?? '') is List) return null; } catch (_) {}
                return AppStrings.adminValidJsonArray;
              },
              decoration: const InputDecoration(border: OutlineInputBorder(), alignLabelWithHint: true),
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
            const SizedBox(height: 20),
            Text(AppStrings.adminDebriefJson, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(AppStrings.adminDebriefHelp),
            const SizedBox(height: 10),
            TextFormField(
              controller: _debrief,
              minLines: 9,
              maxLines: 20,
              validator: (value) {
                try { if (jsonDecode(value ?? '') is Map) return null; } catch (_) {}
                return AppStrings.adminValidJsonObject;
              },
              decoration: const InputDecoration(border: OutlineInputBorder(), alignLabelWithHint: true),
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(onPressed: _submit, icon: const Icon(Icons.save_outlined), label: Text(AppStrings.adminSaveIncident)),
          ],
        ),
      ),
    );
  }
}
