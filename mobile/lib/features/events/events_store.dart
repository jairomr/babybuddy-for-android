import 'dart:convert';
import '../../core/network/babybuddy_api.dart';

class CalendarEntry {
  CalendarEntry(Map<String, dynamic> row, {required this.medication})
    : id = '${row['id']}',
      title = row['title'] as String,
      detail = row['detail'] as String,
      at = DateTime.parse(row['at'] as String).toLocal(),
      end = row['end'] == null
          ? null
          : DateTime.parse(row['end'] as String).toLocal(),
      taken = row['taken_at'] != null;
  final String id, title, detail;
  final DateTime at;
  final DateTime? end;
  final bool medication, taken;
}

class EventsStore {
  EventsStore(this.api, this.childId);
  final BabyBuddyApi api;
  final String childId;
  List<CalendarEntry> entries = [];
  bool canAdd = false;

  Future<void> load(DateTime month) async {
    final data = await api.request(
      'calendar/?year=${month.year}&month=${month.month}&child_id=$childId',
    );
    final catalog = await api.request('workspace/');
    final unique = <String, CalendarEntry>{};
    for (final day in data['days'] as List) {
      if (day['in_month'] != true) continue;
      for (final kind in ['events', 'doses']) {
        for (final row in day[kind] as List) {
          unique['$kind:${row['id']}'] = CalendarEntry(
            Map<String, dynamic>.from(row),
            medication: kind == 'doses',
          );
        }
      }
    }
    entries = unique.values.toList()..sort((a, b) => a.at.compareTo(b.at));
    canAdd = (catalog['resources'] as List).any(
      (r) => r['kind'] == 'events' && r['can_add'] == true,
    );
  }

  Future<Map<String, dynamic>> form([String? id]) => api.request(
    id == null
        ? 'workspace/forms/events/?child_id=$childId'
        : 'workspace/resources/events/$id/',
  );

  Future<void> save(Map<String, dynamic> values, {String? id}) async {
    await api.request(
      'workspace/resources/events/${id == null ? '' : '$id/'}',
      form: {'values': jsonEncode(values)},
    );
  }
}
