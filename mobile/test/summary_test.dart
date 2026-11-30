import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/summary/summary_store.dart';
import 'support/summary_fakes.dart';

void main() {
  test('disposed summaries ignore a late response', () async {
    final api = SummaryFakeApi()..delay = Completer<Map<String, dynamic>>();
    addTearDown(api.close);
    final store = SummaryStore(api, '7', clock: () => summaryNow);
    final loading = store.reload();
    store.dispose();
    api.delay!.complete({});
    await loading;
    expect(store.data, isNull);
  });
  test('midnight counts only records starting on the selected local day', () {
    final next = DateTime(2026, 12, 1);
    final data = SummarySnapshot(
      day: next,
      allowed: {'changes'},
      latest: {},
      activities: [
        summaryActivity(
          'a',
          'changes',
          next.subtract(const Duration(seconds: 1)),
        ),
        summaryActivity('b', 'changes', next),
      ],
    );
    expect(data.metric('changes', next).count, 1);
  });
  test(
    'daily totals use complete chart data rather than the first history page',
    () async {
      final api = SummaryFakeApi();
      final store = SummaryStore(api, '7', clock: () => summaryNow);
      addTearDown(api.close);
      addTearDown(store.dispose);
      await store.reload();
      expect(store.data!.metric('feedings', store.now).count, 30);
      expect(
        store.data!.metric('feedings', store.now).last,
        DateTime(2026, 11, 30, 8, 15),
      );
      expect(store.data!.metric('changes', store.now).count, 1);
      expect(
        store.data!.metric('changes', store.now).last,
        DateTime(2026, 11, 30, 10),
      );
      expect(store.data!.metric('notes', store.now).last, isNull);
      expect(api.requests.every((r) => r.contains('child_id=7')), true);
    },
  );
  test('overnight and overlapping sleep count only time inside today once', () {
    final snapshot = SummarySnapshot(
      day: summaryDay(summaryNow),
      allowed: {'sleep'},
      latest: {},
      activities: [
        summaryActivity(
          's1',
          'sleep',
          DateTime(2026, 11, 29, 23),
          end: DateTime(2026, 11, 30, 2),
        ),
        summaryActivity(
          's2',
          'sleep',
          DateTime(2026, 11, 30, 1),
          end: DateTime(2026, 11, 30, 3),
        ),
        summaryActivity(
          's3',
          'sleep',
          DateTime(2026, 11, 30, 4),
          end: DateTime(2026, 11, 30, 5),
        ),
      ],
    );
    final metric = snapshot.metric('sleep', summaryNow);
    expect(metric.count, 2);
    expect(metric.seconds, 4 * 3600);
  });
  test(
    'future records, active timers and duplicate identifiers cannot inflate counts',
    () {
      final row = summaryActivity('f1', 'feedings', DateTime(2026, 11, 30, 8));
      final snapshot = SummarySnapshot(
        day: summaryDay(summaryNow),
        allowed: {'feedings'},
        latest: {},
        activities: [
          row,
          row,
          summaryActivity('f2', 'feedings', DateTime(2026, 11, 30, 13)),
          summaryActivity(
            'f3',
            'feedings',
            DateTime(2026, 11, 30, 9),
            ongoing: true,
          ),
          summaryActivity(
            't1',
            'timers',
            DateTime(2026, 11, 30, 10),
            ongoing: true,
          ),
        ],
      );
      expect(snapshot.metric('feedings', summaryNow).count, 1);
    },
  );
  test(
    'refresh failure preserves previous results and overlapping refresh is skipped',
    () async {
      final api = SummaryFakeApi();
      final store = SummaryStore(api, '7', clock: () => summaryNow);
      addTearDown(api.close);
      addTearDown(store.dispose);
      await store.reload();
      final original = store.data;
      api.fail = true;
      await store.reload();
      expect(store.data, same(original));
      expect(store.error, isNotNull);
      api.fail = false;
      api.delay = Completer<Map<String, dynamic>>();
      final refresh = store.reload();
      final count = api.requests.length;
      await store.reload();
      expect(api.requests.length, count);
      api.delay!.complete({
        'server_now': summaryNow.toIso8601String(),
        'categories': [],
        'activities': [],
      });
      await refresh;
      expect(store.data!.allowed, isEmpty);
    },
  );
  test(
    'categories without permission are not requested or presented as zero',
    () async {
      final api = SummaryFakeApi()..allowed = ['changes'];
      final store = SummaryStore(api, '8', clock: () => summaryNow);
      addTearDown(api.close);
      addTearDown(store.dispose);
      await store.reload();
      expect(store.data!.allowed, {'changes'});
      expect(api.requests, hasLength(2));
      expect(api.requests.last, contains('kind=changes'));
    },
  );
}
