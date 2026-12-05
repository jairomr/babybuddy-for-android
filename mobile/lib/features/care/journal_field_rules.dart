const _methods = {
  'solid food': ['parent fed', 'self fed'],
  'formula': ['bottle'],
  'fortified breast milk': ['bottle'],
  'breast milk': ['left breast', 'right breast', 'both breasts'],
};

bool journalFieldVisible(String name, Map<String, dynamic> values) {
  final type = values['type'], method = values['method'];
  final nursing = _methods['breast milk']!.contains(method);
  if (name == 'simultaneous_pumping') return type == 'breast milk' && nursing;
  if (['pumping_side', 'pumping_method', 'pumping_amount_ml'].contains(name)) {
    return type == 'breast milk' &&
        nursing &&
        (values['simultaneous_pumping'] == true ||
            values['simultaneous_pumping'] == 'true');
  }
  if (name == 'food_entries') return type == 'solid food';
  if (name == 'last_breast') return method == 'both breasts';
  if (name == 'left_amount' || name == 'right_amount') {
    return values['amount_mode'] == 'sides';
  }
  if (name == 'amount' || name == 'amount_unit') {
    return type != 'breast milk' &&
        !(type == 'solid food' && values.containsKey('food_entries')) &&
        !nursing;
  }
  return true;
}

List<Map> journalOptions(
  String name,
  List<Map> options,
  Map<String, dynamic> values,
) {
  final type = values['type'];
  if (name == 'method' && _methods.containsKey(type)) {
    return options.where((o) => _methods[type]!.contains(o['value'])).toList();
  }
  if (name == 'amount_unit' &&
      (type == 'formula' || type == 'fortified breast milk')) {
    return options
        .where((o) => ['', 'ml', 'l', 'fl_oz'].contains(o['value']))
        .toList();
  }
  return options;
}

void reconcileJournalType(Map<String, dynamic> values, List<Map> units) {
  final allowed = _methods[values['type']];
  if (allowed == null) return;
  if (!allowed.contains(values['method'])) {
    values['method'] = allowed.length == 1 ? allowed.first : '';
    if (values.containsKey('last_breast')) values['last_breast'] = '';
    if (values['type'] == 'breast milk') {
      for (final name in ['amount', 'amount_kind']) {
        if (values.containsKey(name)) values[name] = '';
      }
    }
  }
  if (values.containsKey('amount_unit') && units.isNotEmpty) {
    final compatible = journalOptions('amount_unit', units, values);
    if (!compatible.any((o) => o['value'] == values['amount_unit'])) {
      values['amount'] = '';
      values['amount_unit'] = compatible.firstOrNull?['value'] ?? '';
    }
  }
}

void normalizeJournalValues(Map<String, dynamic> values) {
  if (values['simultaneous_pumping'] == false ||
      values['simultaneous_pumping'] == 'false') {
    for (final key in ['pumping_side', 'pumping_method', 'pumping_amount_ml']) {
      if (values.containsKey(key)) values[key] = '';
    }
  }
  if (_methods['breast milk']!.contains(values['method'])) {
    for (final key in ['amount', 'amount_kind', 'amount_unit']) {
      if (values.containsKey(key)) values[key] = '';
    }
  }
  if (values.containsKey('last_breast') && values['method'] != 'both breasts') {
    values['last_breast'] = '';
  }
  if (values['amount_mode'] == 'total') {
    values['left_amount'] = '';
    values['right_amount'] = '';
  } else if (values['amount_mode'] == 'sides') {
    final left = double.tryParse(
      '${values['left_amount']}'.replaceAll(',', '.'),
    );
    final right = double.tryParse(
      '${values['right_amount']}'.replaceAll(',', '.'),
    );
    values['amount'] = left == null || right == null ? '' : '${left + right}';
  }
}
