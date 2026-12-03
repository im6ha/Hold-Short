import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hold_short/core/router/app_routes.dart';
import 'package:hold_short/features/incidents/data/models/incident_entry.dart';

/// Opens the briefing for an incident, or the Pro screen if it is locked.
void openIncident(BuildContext context, IncidentEntry entry) {
  if (entry.locked) {
    context.push(AppRoutes.pro);
  } else {
    context.push(AppRoutes.incident(entry.incident.id));
  }
}
