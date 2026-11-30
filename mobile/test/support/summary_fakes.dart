import 'dart:async';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/summary/summary_store.dart';

final summaryNow = DateTime(2026, 11, 30, 12);
Map<String, dynamic> summaryActivity(
  String id,
  String kind,
  DateTime start, {
  DateTime? end,
  bool ongoing = false,
}) => {
  'id': id,
  'kind': kind,
  'label': kind,
  'start_at': start.toIso8601String(),
  'end_at': (end ?? start).toIso8601String(),
  'ongoing': ongoing,
  'point': end == null,
};

class SummaryFakeApi extends BabyBuddyApi {
  SummaryFakeApi() : super('https://example.invalid');
  bool fail = false;
  Completer<Map<String, dynamic>>? delay;
  final requests = <String>[];
  List<Map<String, dynamic>> activities = [
    for (var i = 0; i < 30; i++)
      summaryActivity(
        'feedings:$i',
        'feedings',
        DateTime(2026, 11, 30, 8),
        end: DateTime(2026, 11, 30, 8, 15),
      ),
    summaryActivity('changes:1', 'changes', DateTime(2026, 11, 30, 10)),
    summaryActivity(
      'sleep:1',
      'sleep',
      DateTime(2026, 11, 29, 23),
      end: DateTime(2026, 11, 30, 2),
    ),
  ];
  List<String> allowed = summaryKinds;
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (json != null || form != null) {
      throw StateError('Summary must be read-only');
    }
    requests.add(path);
    if (fail) throw const ApiException(0);
    if (path.startsWith('activity-charts/')) {
      final pending = delay;
      if (pending != null) return pending.future;
      return {
        'server_now': summaryNow.toUtc().toIso8601String(),
        'time_zone': 'UTC',
        'categories': [
          for (final k in allowed) {'kind': k},
        ],
        'activities': activities,
      };
    }
    final query = Uri.parse(path).queryParameters;
    final kind = query['kind'];
    final rows = activities.where((row) => row['kind'] == kind).toList()
      ..sort(
        (a, b) => DateTime.parse(
          b['start_at'] as String,
        ).compareTo(DateTime.parse(a['start_at'] as String)),
      );
    return {
      'count': rows.length,
      'page_size': 20,
      'records': [
        for (final row
            in rows.skip((int.parse(query['page'] ?? '1') - 1) * 20).take(20))
          {
            'child_id': query['child_id'],
            'kind': kind,
            'at': row['start_at'],
            'duration_seconds': DateTime.parse(
              row['end_at'] as String,
            ).difference(DateTime.parse(row['start_at'] as String)).inSeconds,
          },
      ],
    };
  }
}
