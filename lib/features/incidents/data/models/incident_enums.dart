enum IncidentCategory {
  runwaySafety('Runway Safety'),
  weather('Weather'),
  mechanical('Mechanical'),
  fuel('Fuel');

  const IncidentCategory(this.label);

  final String label;
}

enum IncidentDifficulty {
  beginner('Beginner'),
  intermediate('Intermediate'),
  advanced('Advanced');

  const IncidentDifficulty(this.label);

  final String label;
}

enum IncidentStatus { notStarted, inProgress, completed }
