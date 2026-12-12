import 'package:flutter_test/flutter_test.dart';
import 'package:hold_short/features/incidents/data/incident_dummy_data.dart';
import 'package:hold_short/features/incidents/data/models/incident_serialization.dart';

void main() {
  test('bundled incidents round-trip through the admin API JSON contract', () {
    for (final original in dummyIncidents) {
      final json = original.toJson();
      final decoded = IncidentJson.fromJson(json);
      expect(decoded.id, original.id);
      expect(decoded.name, original.name);
      expect(decoded.decisions.length, original.decisions.length);
      expect(decoded.decisions.first.options.length, original.decisions.first.options.length);
      expect(decoded.debrief.factors.length, original.debrief.factors.length);
      expect(decoded.debrief.lessons, original.debrief.lessons);
    }
  });
}
