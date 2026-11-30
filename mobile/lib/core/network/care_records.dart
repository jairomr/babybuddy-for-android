import 'babybuddy_api.dart';

String careDate(DateTime day) =>
    '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

/// Feeding intervals start at the saved completion; other records use their timestamp.
Future<DateTime?> latestCareRecord(
  BabyBuddyApi api,
  String childId,
  String kind,
  DateTime now, {
  List<dynamic>? activities,
}) async {
  DateTime? latest;
  if (kind == 'feedings') {
    if (activities == null) {
      final day = now.toLocal();
      final from = careDate(DateTime(day.year, day.month, day.day - 2));
      final to = careDate(DateTime(day.year, day.month, day.day + 2));
      final chart = await api.request(
        'activity-charts/?child_id=$childId&start_date=$from&end_date=$to',
      );
      activities = chart['activities'] as List;
    }
    // This untruncated period includes records that started earlier but ended recently.
    for (final row in activities) {
      if (row['kind'] != kind ||
          row['ongoing'] == true ||
          row['end_at'] == null) {
        continue;
      }
      final end = DateTime.parse(row['end_at'] as String).toLocal();
      if (!end.isAfter(now) && (latest == null || end.isAfter(latest))) {
        latest = end;
      }
    }
    if (latest != null) return latest;
  }
  for (var page = 1; ; page++) {
    final result = await api.request(
      'workspace/history/?child_id=$childId&kind=$kind&page=$page',
    );
    final records = result['records'] as List;
    for (final row in records) {
      if ('${row['child_id']}' != childId || row['kind'] != kind) continue;
      var time = DateTime.parse(row['at'] as String).toLocal();
      if (kind == 'feedings') {
        if (row['duration_seconds'] == null) continue;
        time = time.add(
          Duration(seconds: row['duration_seconds'] as int? ?? 0),
        );
      }
      if (time.isAfter(now)) continue;
      if (kind != 'feedings') return time;
      if (latest == null || time.isAfter(latest)) latest = time;
    }
    if (page * (result['page_size'] as int) >= (result['count'] as int)) {
      return latest;
    }
    if (records.isEmpty || (result['page_size'] as int) <= 0) {
      throw const ApiException(502);
    }
  }
}
