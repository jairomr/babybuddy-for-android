import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/milestones/milestone_store.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'milestone_test.dart' as fixtures;

class PeriodApi extends fixtures.MilestoneApi {
  bool reportFails = false;
  final requests = <String>[];
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    requests.add(path);
    if (path.startsWith('reports/')) {
      if (reportFails) throw const ApiException(403);
      return {
        'milestones': [
          {
            ...fixtures.row(
              code: 'old-reference-achieved-now',
              end: '2026-08-31',
            ),
            'day': '2026-11-15',
          },
          {...fixtures.row(code: 'previous-achievement'), 'day': '2026-10-31'},
        ],
      };
    }
    return super.request(path, json: json, form: form);
  }
}

void main() {
  test(
    'pending accumulates prior periods, achieved uses observation date not reference window',
    () async {
      final api = PeriodApi();
      addTearDown(api.close);
      api.rows = [
        fixtures.row(
          code: 'late',
          start: '2026-08-01',
          end: '2026-08-31',
          status: 'overdue',
        ),
        fixtures.row(code: 'current'),
        fixtures.row(code: 'future', start: '2026-12-01', end: '2026-12-31'),
        fixtures.row(code: 'done-before', achieved: '2026-10-20'),
        fixtures.row(
          code: 'done-after-historical',
          start: '2026-09-01',
          end: '2026-09-30',
          achieved: '2026-11-10',
        ),
      ];
      final store = MilestoneStore(
        api,
        '7',
        clock: () => DateTime(2026, 11, 20),
      )..periodView = true;
      addTearDown(store.dispose);
      await store.refresh();
      expect(store.pendingItems.map((i) => i.code), ['late', 'current']);
      expect(store.achievedItems.map((i) => i.code), [
        'old-reference-achieved-now',
      ]);
      expect(store.cutoff, DateTime(2026, 11, 20));
      await store.changeMonth(-1);
      expect(store.month, DateTime(2026, 10));
      expect(store.cutoff, DateTime(2026, 10, 31));
      expect(store.pendingItems.map((i) => i.code), [
        'late',
        'done-after-historical',
      ]);
      expect(store.achievedItems.map((i) => i.code), ['previous-achievement']);
      expect(api.requests, contains('milestones/?child_id=7&day=2026-10-31'));
      api.reportFails = true;
      await store.changeMonth(-1);
      expect(store.month, DateTime(2026, 10));
      expect(store.error, isA<ApiException>());
      expect(store.achievedItems.single.code, 'previous-achievement');
    },
  );
}
