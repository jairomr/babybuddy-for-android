import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/countdowns/countdown_store.dart';
import 'support/countdown_fakes.dart';

void main() {
  test(
    'successful start and cancellation immediately reconcile native alarms',
    () async {
      final api = CountdownFakeApi();
      addTearDown(api.close);
      final changes = <String>[];
      final store = CountdownStore(
        api,
        childId: '7',
        childName: 'Test',
        storage: CountdownMemoryStorage(),
        onActivityChanged: (row, now) async {
          changes.add(row['status'] as String);
        },
      );
      addTearDown(store.dispose);
      await store.initialize();
      await store.start(store.presets.single);
      expect(changes, ['running']);
      await store.cancel(store.items.single);
      expect(changes, ['running', 'cancelled']);
    },
  );
  test(
    'refresh preserves controls and rejects a stale read after cancellation',
    () async {
      final api = CountdownFakeApi()..item = activityFixture();
      final store = CountdownStore(
        api,
        childId: '7',
        childName: 'Test',
        storage: CountdownMemoryStorage(),
      );
      addTearDown(api.close);
      addTearDown(store.dispose);
      await store.initialize();
      final delayed = Completer<Map<String, dynamic>>();
      api.delayedRead = delayed;
      final refresh = store.refresh();
      expect(store.busy, false);
      expect(store.syncing, true);
      expect(store.items.single.status, 'running');
      final reads = api.reads;
      await store.refresh();
      expect(api.reads, reads);
      await store.cancel(store.items.single);
      expect(store.items, isEmpty);
      delayed.complete({
        'items': [activityFixture()],
      });
      await refresh;
      expect(store.items, isEmpty);
      expect(store.syncing, false);
    },
  );
  test('failed background refresh retains the last valid countdown', () async {
    final api = CountdownFakeApi()..item = activityFixture();
    final store = CountdownStore(
      api,
      childId: '7',
      childName: 'Test',
      storage: CountdownMemoryStorage(),
    );
    addTearDown(api.close);
    addTearDown(store.dispose);
    await store.initialize();
    final delayed = Completer<Map<String, dynamic>>();
    api.delayedRead = delayed;
    final refresh = store.refresh();
    final failure = expectLater(refresh, throwsA(isA<ApiException>()));
    delayed.completeError(const ApiException(0));
    await failure;
    expect(store.items.single.status, 'running');
    expect(store.busy, false);
    expect(store.error, isA<ApiException>());
  });
  test(
    'remaining time uses server deadline and zero does not imply completion',
    () {
      final item = CountdownActivity.fromJson(activityFixture());
      expect(
        item.remaining(countdownNow.add(const Duration(seconds: 1))),
        1199,
      );
      expect(item.remaining(countdownNow.add(const Duration(hours: 1))), 0);
      expect(item.status, 'running');
      expect(item.progress(countdownNow.add(const Duration(minutes: 10))), .5);
      expect(countdownClock(3601), '01:00:01');
    },
  );
  test(
    'lost response survives reopening and replays original start UUID',
    () async {
      final api = CountdownFakeApi();
      final storage = CountdownMemoryStorage();
      addTearDown(api.close);
      final first = CountdownStore(
        api,
        childId: '7',
        childName: 'Test',
        storage: storage,
      );
      addTearDown(first.dispose);
      await first.initialize();
      api.loseStart = true;
      await expectLater(
        first.start(first.presets.single),
        throwsA(isA<ApiException>()),
      );
      final reopened = CountdownStore(
        api,
        childId: '7',
        childName: 'Test',
        storage: storage,
      );
      addTearDown(reopened.dispose);
      await reopened.initialize();
      await reopened.start(reopened.presets.single);
      expect(api.starts.first, api.starts.last);
      expect(
        api.starts.singleWhere((v) => v == api.starts.first)['child_id'],
        7,
      );
      expect(reopened.items, hasLength(1));
    },
  );
  test(
    'concurrent start is blocked and invalid duration never sends',
    () async {
      final api = CountdownFakeApi();
      addTearDown(api.close);
      final store = CountdownStore(
        api,
        childId: '7',
        childName: 'Test',
        storage: CountdownMemoryStorage(),
      );
      addTearDown(store.dispose);
      await store.initialize();
      final first = store.start(store.presets.single);
      await expectLater(
        store.start(store.presets.single),
        throwsA(isA<ApiException>()),
      );
      await first;
      expect(api.starts, hasLength(1));
      await expectLater(
        store.savePreset(reason: 'Arroto', minutes: 0, active: true),
        throwsA(isA<ApiException>()),
      );
      await store.cancel(store.items.single);
      await store.refresh(status: 'history');
      expect(store.items.single.status, 'cancelled');
      final old = store.items.single;
      await store.saveNotes(old, 'Observação');
      await expectLater(
        store.saveNotes(old, 'Sobrescrever'),
        throwsA(isA<ApiException>()),
      );
      expect(store.items.single.notes, 'Observação');
    },
  );
}
