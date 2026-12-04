bool treatmentFieldVisible(String name, Map<String, dynamic> values) {
  if (values['schedule_mode'] == 'manual') {
    return ![
      'start',
      'interval_minutes',
      'interval_value',
      'interval_unit',
      'daily_times',
      'time_zone',
    ].contains(name);
  }
  return values['schedule_mode'] != 'when_needed' || name != 'daily_times';
}

void normalizeTreatmentValues(Map<String, dynamic> values) {
  if (values['schedule_mode'] == 'manual') {
    values['interval_minutes'] = null;
    values['interval_value'] = '';
    values['daily_times'] = '';
  } else if (values['schedule_mode'] == 'when_needed') {
    values['daily_times'] = '';
  }
}
