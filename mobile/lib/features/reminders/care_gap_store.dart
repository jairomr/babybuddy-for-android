import '../session/session_storage.dart';

/// Preferences and confirmed record timestamps are scoped to account and child.
class CareGapStore {
  CareGapStore(this.storage, this.scope);
  final SessionStorage storage;
  final String scope;
  Future<void> _tail = Future.value();
  String get key => 'care-gaps:$scope';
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
      final minutes = settings['${kind}Minutes'] as int?;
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
          .add(Duration(minutes: minutes))
          .subtract(serverNow.difference(deviceNow));
      items.add({
        'key':
            '$scope|${kind}_gap|${child.key}|${anchor.toUtc().toIso8601String()}|$minutes',
        'kind': '${kind}_gap',
        'title': settings['name'] ?? child.key,
        'body': '$minutes min',
        'at': due.millisecondsSinceEpoch,
        'expires': (due.isAfter(deviceNow) ? due : deviceNow)
            .add(const Duration(days: 7))
            .millisecondsSinceEpoch,
      });
    }
  }
  return items;
}
