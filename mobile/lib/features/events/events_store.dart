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
      taken = row['taken_at'] != null,
      skipped = row['status'] == 'skipped',
      pending = row['_pending'] == true;
  final String id, title, detail;
  final DateTime at;
  final DateTime? end;
  final bool medication, taken, skipped, pending;
}

class EventsStore {
  EventsStore(this.api, this.childId);
  final BabyBuddyApi api;
  final String childId;
  List<CalendarEntry> entries = [];
  bool canAdd = false;

  Future<void> load(DateTime month) => _load([month]);

  Future<void> loadWeek(DateTime day) {
    final start = calendarWeekStart(day);
    final end = DateTime(start.year, start.month, start.day + 7);
    final last = DateTime(start.year, start.month, start.day + 6);
    return _load(
      [
        DateTime(start.year, start.month),
        if (start.month != last.month || start.year != last.year)
          DateTime(last.year, last.month),
      ],
      begin: start,
      end: end,
    );
  }

  Future<void> _load(
    List<DateTime> months, {
    DateTime? begin,
    DateTime? end,
  }) async {
    final unique = <String, CalendarEntry>{};
    for (final month in months) {
      final data = await api.request(
        'calendar/?year=${month.year}&month=${month.month}&child_id=$childId',
      );

      for (final day in data['days'] as List) {
        if (begin == null && day['in_month'] != true) continue;
        for (final kind in ['events', 'doses']) {
          for (final row in day[kind] as List) {
            unique['$kind:${row['id']}'] = CalendarEntry(
              Map<String, dynamic>.from(row),
              medication: kind == 'doses',
            );
          }
        }
      }
    }
    final catalog = await api.request('workspace/');
    entries =
        unique.values
            .where(
              (e) =>
                  begin == null ||
                  (e.at.isBefore(end!) &&
                      (e.end ?? DateTime(e.at.year, e.at.month, e.at.day + 1))
                          .isAfter(begin)),
            )
            .toList()
          ..sort((a, b) => a.at.compareTo(b.at));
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

DateTime calendarWeekStart(DateTime day) =>
    DateTime(day.year, day.month, day.day - day.weekday + 1);

bool eventOccursOn(CalendarEntry entry, DateTime day) {
  final start = DateTime(day.year, day.month, day.day);
  final end = DateTime(day.year, day.month, day.day + 1);
  return entry.at.isBefore(end) &&
      (entry.end ?? DateTime(entry.at.year, entry.at.month, entry.at.day + 1))
          .isAfter(start);
}

bool eventNeedsAttention(CalendarEntry entry, DateTime now) {
  if (entry.medication) return false;
  final end =
      entry.end ?? DateTime(entry.at.year, entry.at.month, entry.at.day + 1);
  return !entry.at.isAfter(now.add(const Duration(hours: 1))) &&
      now.isBefore(end);
}
