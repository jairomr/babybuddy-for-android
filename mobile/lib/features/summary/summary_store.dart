import 'package:flutter/foundation.dart';
import '../../core/network/babybuddy_api.dart';
import '../../core/network/care_records.dart';

const summaryKinds = [
  'feedings',
  'changes',
  'sleep',
  'pumping',
  'tummy-times',
  'notes',
];
DateTime summaryDay(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}

String summaryDate(DateTime day) =>
    '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

class SummaryMetric {
  const SummaryMetric(this.count, this.seconds, this.last);
  final int count, seconds;
  final DateTime? last;
}

class SummarySnapshot {
  SummarySnapshot({
    required this.day,
    required this.activities,
    required this.latest,
    required this.allowed,
  });
  final DateTime day;
  final List<Map<String, dynamic>> activities;
  final Map<String, DateTime?> latest;
  final Set<String> allowed;

  SummaryMetric metric(String kind, DateTime now) {
    final endOfDay = DateTime(day.year, day.month, day.day + 1);
    final end = now.isBefore(endOfDay) ? now : endOfDay;
    var count = 0;
    final intervals = <(DateTime, DateTime)>[];
    final seen = <String>{};
    for (final row in activities) {
      if (row['kind'] != kind ||
          row['start_at'] == null ||
          row['ongoing'] == true ||
          !seen.add('${row['id']}')) {
        continue;
      }
      final start = DateTime.parse(row['start_at'] as String).toLocal();
      if (!start.isBefore(day) &&
          start.isBefore(endOfDay) &&
          !start.isAfter(now)) {
        count++;
      }
      if (row['end_at'] == null || row['point'] == true) continue;
      final finish = DateTime.parse(row['end_at'] as String).toLocal();
      final a = start.isBefore(day) ? day : start;
      final b = finish.isAfter(end) ? end : finish;
      if (b.isAfter(a)) intervals.add((a, b));
    }
    // Merge overlapping records so a minute of sleep is counted only once.
    intervals.sort((a, b) => a.$1.compareTo(b.$1));
    var seconds = 0;
    DateTime? start, finish;
    for (final interval in intervals) {
      if (finish == null || interval.$1.isAfter(finish)) {
        if (start != null && finish != null) {
          seconds += finish.difference(start).inSeconds;
        }
        start = interval.$1;
        finish = interval.$2;
      } else if (interval.$2.isAfter(finish)) {
        finish = interval.$2;
      }
    }
    if (start != null && finish != null) {
      seconds += finish.difference(start).inSeconds;
    }
    return SummaryMetric(count, seconds, latest[kind]);
  }
}

class SummaryStore extends ChangeNotifier {
  SummaryStore(this.api, this.childId, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now;
  final BabyBuddyApi api;
  final String childId;
  final DateTime Function() clock;
  Duration _offset = Duration.zero;
  DateTime get now => clock().add(_offset).toLocal();
  SummarySnapshot? data;
  DateTime? requestedDay;
  Object? error;
  bool loading = false, _alive = true;
  void _notify() {
    if (_alive) notifyListeners();
  }

  @override
  void dispose() {
    _alive = false;
    super.dispose();
  }

  Future<void> reload() async {
    if (!_alive || loading) return;
    loading = true;
    error = null;
    _notify();
    try {
      final day = summaryDay(now);
      requestedDay = day;
      // Charts use the server's zone; surrounding dates cover the device's entire day.
      final from = summaryDate(DateTime(day.year, day.month, day.day - 2));
      final to = summaryDate(DateTime(day.year, day.month, day.day + 2));
      final chart = await api.request(
        'activity-charts/?child_id=$childId&start_date=$from&end_date=$to',
      );
      if (!_alive) return;
      _offset = DateTime.parse(
        chart['server_now'] as String,
      ).difference(clock());
      final at = now;
      final allowed = (chart['categories'] as List)
          .map((c) => c['kind'] as String)
          .where(summaryKinds.contains)
          .toSet();
      final values = await Future.wait(
        allowed.map(
          (kind) async => MapEntry(
            kind,
            await latestCareRecord(
              api,
              childId,
              kind,
              at,
              activities: chart['activities'] as List,
            ),
          ),
        ),
      );
      if (!_alive) return;
      data = SummarySnapshot(
        day: summaryDay(at),
        activities: (chart['activities'] as List)
            .map((r) => Map<String, dynamic>.from(r as Map))
            .toList(),
        latest: Map.fromEntries(values),
        allowed: allowed,
      );
    } catch (e) {
      if (_alive) error = e;
    } finally {
      loading = false;
      _notify();
    }
  }
}
