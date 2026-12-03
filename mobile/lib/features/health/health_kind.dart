import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

enum HealthKind {
  incident('incidents', 'situation', 'time', Icons.assignment_outlined),
  weight('weight', 'weight', 'date', Icons.monitor_weight_outlined),
  height('height', 'height', 'date', Icons.height),
  head('head-circumference', 'head_circumference', 'date', Icons.face_outlined),
  temperature('temperature', 'temperature', 'time', Icons.thermostat),
  bmi('bmi', 'bmi', 'date', Icons.insights_outlined);

  const HealthKind(this.resource, this.field, this.timeField, this.icon);
  final String resource, field, timeField;
  final IconData icon;
  bool get isMetric => this != incident;
  bool get hasTime => timeField == 'time';
  String label(AppLocalizations l) => switch (this) {
    incident => l.healthIncidents,
    weight => l.healthWeight,
    height => l.healthHeight,
    head => l.healthHead,
    temperature => l.healthTemperature,
    bmi => l.healthBmi,
  };
  static HealthKind? fromResource(String? resource) =>
      values.where((kind) => kind.resource == resource).firstOrNull;
}

String healthValue(Map<String, dynamic> row) => (row['details'] as List? ?? [])
    .map((item) => '${item['value']}')
    .join(' · ');
