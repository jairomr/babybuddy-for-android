import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/milestones/milestone_store.dart';

final today = DateTime(2026, 11, 30, 12);
Map<String, dynamic> row({
  String code = 'current',
  String? start = '2026-11-01',
  String end = '2026-11-30',
  String? achieved,
  String status = 'expected',
}) => {
  'code': code,
  'text': 'Lifts head',
  'source': 'Brazil',
  'starts_on': start,
  'expected_on': end,
  'achieved_on': achieved,
  'status': status,
};

class MilestoneApi extends BabyBuddyApi {
  MilestoneApi() : super('http://localhost');
  List<Map<String, dynamic>> rows = [row()];
  Object? readError, writeError;
  Completer<void>? hold;
  bool allowed = true;
  int writes = 0;
  Map<String, dynamic>? written;
  String? path;
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    this.path = path;
    if (json != null) {
      writes++;
      written = json;
      if (hold != null) await hold!.future;
      if (writeError != null) throw writeError!;
      rows = [
        for (final row in rows)
          row['code'] == json['code']
              ? {...row, 'achieved_on': json['day'], 'status': 'achieved'}
              : row,
      ];
      return {'saved': true};
    }
    if (readError != null) throw readError!;
    if (path.startsWith('reports/')) {
      return {
        'milestones': [
          for (final row in rows)
            if (row['achieved_on'] != null) {...row, 'day': row['achieved_on']},
        ],
      };
    }
    return {'items': rows, 'birth_date': '2026-08-01', 'can_mark': allowed};
  }
}

void main() {
  test('filters inclusive boundaries, future, overdue and achievements', () {
    expect(Milestone(row()).visibleOn(today), isTrue);
    expect(Milestone(row(start: '2026-11-30')).visibleOn(today), isTrue);
    expect(Milestone(row(start: null)).visibleOn(today), isTrue);
    for (final data in [
      row(start: '2026-12-01'),
      row(end: '2026-11-29'),
      row(achieved: '2026-11-01'),
      row(status: 'overdue'),
    ]) {
      expect(Milestone(data).visibleOn(today), isFalse);
    }
    expect(milestoneDate(DateTime(2026, 1, 2)), '2026-01-02');
  });
  test(
    'reads child and day, confirms mark and blocks duplicate operations',
    () async {
      final api = MilestoneApi();
      final store = MilestoneStore(api, '7', clock: () => today);
      await store.refresh();
      expect(api.path, contains('child_id=7&day=2026-11-30'));
      final item = store.items.single;
      api.hold = Completer<void>();
      final pending = store.mark(item, DateTime(2026, 10, 20));
      await store.mark(item, today);
      await store.refresh();
      expect(store.items, hasLength(1));
      expect(api.writes, 1);
      api.hold!.complete();
      await pending;
      expect(store.items, isEmpty);
      expect(api.written, {
        'child_id': 7,
        'code': 'current',
        'day': '2026-10-20',
        'achieved': true,
      });
      store.dispose();
    },
  );
  test('validates dates and permission without writing', () async {
    final api = MilestoneApi();
    final store = MilestoneStore(api, '7', clock: () => today);
    await store.refresh();
    final item = store.items.single;
    for (final day in [DateTime(2026, 7, 31), DateTime(2026, 12, 1)]) {
      await store.mark(item, day);
      expect(store.error, isA<ApiException>());
    }
    store.canMark = false;
    await store.mark(item, today);
    expect(api.writes, 0);
    store.dispose();
  });
  test('read failure and definite write failure retain records', () async {
    final api = MilestoneApi();
    final store = MilestoneStore(api, '7', clock: () => today);
    await store.refresh();
    api.readError = const ApiException(403);
    await store.refresh();
    expect(store.items, hasLength(1));
    expect(store.loading, isFalse);
    api.writeError = const ApiException(422);
    await store.mark(store.items.single, today);
    expect(store.items, hasLength(1));
    expect(store.saving, isFalse);
    store.dispose();
  });
  test(
    'uncertain save reconciles without replay and blocks until read succeeds',
    () async {
      final api = MilestoneApi();
      final store = MilestoneStore(api, '7', clock: () => today);
      await store.refresh();
      final item = store.items.single;
      api.writeError = const ApiException(500, uncertain: true);
      api.readError = const ApiException(503);
      await store.mark(item, today);
      expect(store.uncertainCode, 'current');
      await store.mark(item, today);
      expect(api.writes, 1);
      api.readError = null;
      api.rows = [row(achieved: '2026-11-30')];
      await store.refresh();
      expect(store.uncertainCode, isNull);
      expect(store.items, isEmpty);
      api.rows = [row()];
      await store.refresh();
      api.rows = [row(achieved: '2026-11-30')];
      await store.mark(store.items.single, today);
      expect(store.items, isEmpty);
      store.dispose();
    },
  );
  test(
    'disposal while loading or saving does not notify dead listeners',
    () async {
      final api = MilestoneApi();
      final store = MilestoneStore(api, '7');
      final read = store.refresh();
      await store.refresh();
      store.dispose();
      await read;
      final other = MilestoneStore(api, '7', clock: () => today);
      await other.refresh();
      api.hold = Completer<void>();
      final write = other.mark(other.items.single, today);
      other.dispose();
      api.hold!.complete();
      await write;
    },
  );
}
