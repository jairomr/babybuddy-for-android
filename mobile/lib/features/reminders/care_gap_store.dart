import '../session/session_storage.dart';

/// Profile cache and confirmed timestamps, scoped to account and child.
class CareGapStore {
  CareGapStore(this.storage, this.scope);
  final SessionStorage storage;
  final String scope;
  Future<void> _tail = Future.value();
  String get key => 'profile-care-gaps:$scope';
  Future<Map<String, dynamic>> read() async {
    await _tail;
    return await storage.read(key) ?? {};
  }

  Future<void> update(
    void Function(Map<String, dynamic>) change, {
    bool Function()? valid,
  }) {
    final operation = _tail.then((_) async {
      final data = await storage.read(key) ?? {};
      if (valid != null && !valid()) return;
      change(data);
      await storage.write(key, data);
    });
    _tail = operation.catchError((Object _) {});
    return operation;
  }
}

List<Map<String, dynamic>> careGapPlan(
  Map<String, dynamic> children, {
  required String scope,
  required DateTime serverNow,
  required DateTime deviceNow,
}) {
  final items = <Map<String, dynamic>>[];
  for (final child in children.entries) {
    final settings = child.value as Map;
    for (final kind in ['feeding', 'diaper']) {
      final minutes = settings['${kind}Minutes'] as num?;
      final anchor = DateTime.tryParse(
        settings['${kind}Last'] as String? ?? '',
      );
      if (settings['${kind}Enabled'] != true ||
          minutes == null ||
          minutes <= 0 ||
          anchor == null ||
          anchor.isAfter(serverNow)) {
        continue;
      }
      final due = anchor
          .add(
            Duration(
              microseconds: (minutes * Duration.microsecondsPerMinute).round(),
            ),
          )
          .subtract(serverNow.difference(deviceNow));
      items.add({
        'key':
            '$scope|${kind}_gap|${child.key}|${anchor.toUtc().toIso8601String()}|$minutes',
        'kind': '${kind}_gap',
        'title': settings['name'] ?? child.key,
        'body':
            '${minutes % 1 == 0 ? minutes.toInt() : minutes.toStringAsFixed(1)} min',
        'at': due.millisecondsSinceEpoch,
        'expires': (due.isAfter(deviceNow) ? due : deviceNow)
            .add(const Duration(days: 7))
            .millisecondsSinceEpoch,
      });
    }
  }
  return items;
}

/// Same priority as the web profile: daily diaper target overrides interval.
Map<String, dynamic> childGapSettings(Map child) {
  num? positive(Object? value) =>
      value is num && value.isFinite && value > 0 ? value : null;
  final feeding = positive(child['feeding_interval_minutes']);
  final target = positive(child['diaper_daily_target']);
  final diaper = target == null
      ? positive(child['diaper_interval_minutes'])
      : 1440 / target;
  return {
    'name': child['name'],
    'feedingEnabled': feeding != null,
    'feedingMinutes': feeding,
    'diaperEnabled': diaper != null,
    'diaperMinutes': diaper,
    'diaperDailyTarget': target,
  };
}
