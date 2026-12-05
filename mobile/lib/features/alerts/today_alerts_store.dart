import '../reminders/diaper_stock_alerts.dart';
import '../events/events_store.dart';
import 'package:flutter/foundation.dart';
import '../../core/network/babybuddy_api.dart';
import '../../core/network/care_records.dart';
import '../care/care_store.dart';
import '../reminders/care_gap_store.dart';

bool doseNeedsAttention(ScheduledDose dose, String childId, DateTime now) =>
    dose.childId == childId &&
    !dose.resolved &&
    !dose.scheduledAt.isAfter(now.add(const Duration(minutes: 15)));

bool intervalExpired(DateTime? last, num? minutes, DateTime now) =>
    last != null &&
    minutes != null &&
    minutes > 0 &&
    !last.isAfter(now) &&
    now.difference(last).inMicroseconds >
        minutes * Duration.microsecondsPerMinute;

/// Reconstruct pending doses from server calendars, including previous months.
/// No local assumption that yesterday's missing dose was completed.
class TodayAlertsStore extends ChangeNotifier {
  TodayAlertsStore(this.api, this.childId, {required this.clock});
  final BabyBuddyApi api;
  final String childId;
  final DateTime Function() clock;
  List<Map<String, dynamic>> diaperAlerts = [];
  List<ScheduledDose> doses = [];
  List<CalendarEntry> events = [];
  Map<String, dynamic> intervals = {};
  Map<String, DateTime?> latest = {};
  bool loading = false, disposed = false, queued = false;
  int generation = 0;
  Object? error;
  void changed() {
    if (!disposed) notifyListeners();
  }

  void invalidate() {
    generation++;
  }

  @override
  void dispose() {
    disposed = true;
    generation++;
    super.dispose();
  }

  Future<List<ScheduledDose>> readDoses(DateTime at, int revision) async {
    DateTime? first;
    try {
      for (var page = 1; ; page++) {
        if (disposed || revision != generation) return [];
        final result = await api.request(
          'workspace/resources/treatments/?child_id=$childId&page=$page',
        );
        final rows = result['rows'] as List;
        for (final row in rows) {
          final start = DateTime.parse(row['at'] as String).toLocal();
          if (first == null || start.isBefore(first)) first = start;
        }
        if (page * (result['page_size'] as int) >= (result['count'] as int)) {
          break;
        }
        if (rows.isEmpty || (result['page_size'] as int) <= 0) {
          throw const ApiException(502);
        }
      }
    } on ApiException catch (e) {
      if (e.status == 403) return [];
      rethrow;
    }
    if (first == null) return [];
    // Adjacent months cover server/device timezone boundaries.
    // Include tomorrow's first dose when it enters the 15-minute window.
    final until = at.add(const Duration(days: 1));
    final found = <String, ScheduledDose>{};
    var month = DateTime(first.year, first.month - 1);
    final lastMonth = DateTime(until.year, until.month + 1);
    while (!month.isAfter(lastMonth)) {
      if (disposed || revision != generation) return [];
      final data = await api.request(
        'calendar/?year=${month.year}&month=${month.month}&child_id=$childId',
      );
      for (final day in data['days'] as List) {
        if (day['in_month'] != true) continue;
        for (final row in day['doses'] as List) {
          final dose = ScheduledDose(
            id: row['id'] as String,
            childId: childId,
            scheduledAt: DateTime.parse(row['at'] as String).toLocal(),
            title: row['title'] as String,
            detail: row['detail'] as String,
            treatmentId: row['treatment_id'] as int?,
            signature: row['signature'] as String,
            canConfirm: row['can_confirm'] == true,
            canSkip: row['can_skip'] == true,
            pending: row['_pending'] == true,
            asNeeded: row['as_needed'] == true,
            unscheduled: row['unscheduled'] == true,
            skippedAt: row['skipped_at'] == null
                ? null
                : DateTime.parse(row['skipped_at'] as String).toLocal(),
            takenAt: row['taken_at'] == null
                ? null
                : DateTime.parse(row['taken_at'] as String).toLocal(),
          );
          if (!dose.resolved) found[dose.id] = dose;
        }
      }
      month = DateTime(month.year, month.month + 1);
    }
    return found.values.toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
  }

  Future<List<CalendarEntry>> readEvents(DateTime at) async {
    final until = at.add(const Duration(hours: 1));
    final months = [
      DateTime(at.year, at.month),
      if (until.year != at.year || until.month != at.month)
        DateTime(until.year, until.month),
    ];
    final found = <String, CalendarEntry>{};
    for (final month in months) {
      final data = await api.request(
        'calendar/?year=${month.year}&month=${month.month}&child_id=$childId',
      );
      for (final day in data['days'] as List) {
        for (final raw in (day['events'] as List? ?? [])) {
          final row = Map<String, dynamic>.from(raw as Map);
          found['${row['id']}'] = CalendarEntry(row, medication: false);
        }
      }
    }
    return found.values.toList()..sort((a, b) => a.at.compareTo(b.at));
  }

  Future<void> refresh() async {
    if (disposed) return;
    if (loading) {
      queued = true;
      return;
    }
    final revision = generation;
    loading = true;
    changed();
    try {
      final dashboard = await api.request('dashboard/');
      final row = (dashboard['children'] as List)
          .where((row) => '${row['id']}' == childId)
          .firstOrNull;
      if (row == null) throw const ApiException(403);
      final nextIntervals = childGapSettings(row as Map);
      final nextLatest = <String, DateTime?>{};
      final at = clock();
      for (final kind in ['feeding', 'diaper']) {
        if (nextIntervals['${kind}Enabled'] != true) continue;
        try {
          nextLatest[kind] = await latestCareRecord(
            api,
            childId,
            kind == 'feeding' ? 'feedings' : 'changes',
            at,
          );
        } on ApiException catch (e) {
          if (e.status != 403) rethrow;
        }
      }
      final nextDiapers = await readDiaperAlerts(api);
      final nextDoses = await readDoses(at, revision);
      final nextEvents = await readEvents(at);
      if (disposed || revision != generation) return;
      diaperAlerts = nextDiapers
          .where((row) => "${row['child_id']}" == childId)
          .toList();
      intervals = nextIntervals;
      latest = nextLatest;
      doses = nextDoses;
      events = nextEvents;
      error = null;
    } catch (e) {
      if (!disposed && revision == generation) error = e;
    } finally {
      loading = false;
      changed();
      if (queued && !disposed) {
        queued = false;
        await refresh();
      }
    }
  }
}
