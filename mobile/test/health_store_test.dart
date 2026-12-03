import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/health/health_kind.dart';
import 'package:babybuddy_mobile/features/health/health_store.dart';
import 'package:babybuddy_mobile/features/health/health_chart.dart';
import 'support/health_fakes.dart';
import 'support/bath_fakes.dart';

void main() {
  late HealthFakeApi api;
  late BathMemoryStorage storage;
  setUp(() {
    api = HealthFakeApi();
    storage = BathMemoryStorage();
  });
  tearDown(() => api.close());
  HealthRecordStore record(HealthKind kind, {String child = '7'}) =>
      HealthRecordStore(
        api,
        child,
        kind,
        storage: storage,
        clock: () => healthNow,
      );
  test(
    'incident choices have no intensity default and draft is scoped and recovered',
    () async {
      final store = record(HealthKind.incident);
      addTearDown(store.dispose);
      await store.initialize();
      expect(store.value('intensity'), '');
      expect(store.valid, isFalse);
      store.update('situation', '2');
      store.update('notes', 'Observed');
      await store.persist();
      final recovered = record(HealthKind.incident);
      addTearDown(recovered.dispose);
      await recovered.initialize();
      expect(recovered.value('situation'), '2');
      expect(recovered.value('notes'), 'Observed');
      final other = record(HealthKind.incident, child: '8');
      addTearDown(other.dispose);
      await other.initialize();
      expect(other.value('situation'), '');
      expect(await store.save(), isTrue);
      expect(api.healthWrites.single, containsPair('intensity', ''));
      expect(api.healthWrites.single['child'], 7);
      expect(api.healthWrites.single['time'], healthNow.toIso8601String());
      expect(await storage.read(store.draftKey), isNull);
    },
  );
  test(
    'decimal comma, calendar day and profile unit are preserved without client conversion',
    () async {
      api.healthUnit = 'lb';
      final store = record(HealthKind.weight);
      addTearDown(store.dispose);
      await store.initialize();
      store.update('weight', '12,5');
      store.update('date', '2026-11-30');
      store.update('measured_time', '23:45');
      await store.persist();
      api.healthUnit = 'kg';
      final restored = record(HealthKind.weight);
      addTearDown(restored.dispose);
      await restored.initialize();
      expect(restored.value('unit'), 'lb');
      expect(await restored.save(), isTrue);
      expect(api.healthWrites.single, containsPair('weight', '12.5'));
      expect(api.healthWrites.single, containsPair('unit', 'lb'));
      expect(api.healthWrites.single, containsPair('date', '2026-11-30'));
      expect(api.healthWrites.single, containsPair('measured_time', '23:45'));
    },
  );
  test('nonfinite values and removed situation cannot be submitted', () async {
    final store = record(HealthKind.weight);
    addTearDown(store.dispose);
    await store.initialize();
    for (final value in ['', 'NaN', 'Infinity', 'x']) {
      store.update('weight', value);
      expect(await store.save(), isFalse);
    }
    final incident = record(HealthKind.incident);
    addTearDown(incident.dispose);
    await incident.initialize();
    incident.update('situation', '999');
    expect(await incident.save(), isFalse);
    expect(api.healthWrites, isEmpty);
  });
  test(
    'concurrent writes and persisted uncertainty block duplicates, validation permits correction',
    () async {
      final store = record(HealthKind.incident);
      addTearDown(store.dispose);
      await store.initialize();
      store.update('situation', '1');
      api.healthPending = Completer<void>();
      api.writeFailure = const ApiException(0, uncertain: true);
      final pending = store.save();
      await Future<void>.delayed(Duration.zero);
      expect(await store.save(), isFalse);
      store.update('situation', '2');
      expect(store.value('situation'), '1');
      api.healthPending!.complete();
      expect(await pending, isFalse);
      final restored = record(HealthKind.incident);
      addTearDown(restored.dispose);
      await restored.initialize();
      expect(restored.uncertain, isTrue);
      expect(await restored.save(), isFalse);
      await restored.acknowledgeMissing();
      api.writeFailure = const ApiException(422);
      expect(await restored.save(), isFalse);
      expect(restored.uncertain, isFalse);
      api.writeFailure = null;
      expect(await restored.save(), isTrue);
    },
  );
  test(
    'storage failure prevents network and confirmed save never becomes repeatable',
    () async {
      final store = record(HealthKind.weight);
      addTearDown(store.dispose);
      await store.initialize();
      store.update('weight', '6');
      await store.persist();
      storage.failWrite = true;
      expect(await store.save(), isFalse);
      expect(api.healthWrites, isEmpty);
      storage.failWrite = false;
      storage.failDelete = true;
      expect(await store.save(), isTrue);
      expect(await store.save(), isFalse);
      final restored = record(HealthKind.weight);
      addTearDown(restored.dispose);
      await restored.initialize();
      expect(restored.uncertain, isTrue);
    },
  );
  test(
    'catalog reads only permitted metrics and keeps snapshots on temporary errors',
    () async {
      final catalog = HealthCatalog(api, '7');
      addTearDown(catalog.dispose);
      await catalog.reload();
      expect(catalog.latest.length, 5);
      api.healthFailure = const ApiException(500);
      await catalog.reload();
      expect(catalog.latest.length, 5);
      expect(catalog.error, isNotNull);
      api.healthFailure = null;
      api.healthView = false;
      await catalog.reload();
      expect(catalog.latest, isEmpty);
      api.healthAdd = false;
      await catalog.reload();
      expect(catalog.can(HealthKind.weight, 'add'), isFalse);
      final store = record(HealthKind.weight);
      addTearDown(store.dispose);
      await store.initialize();
      expect(store.ready, isFalse);
      expect(await store.save(), isFalse);
    },
  );
  test(
    'history paginates, retains failed page, and fetches complete report for selected child',
    () async {
      final history = HealthHistoryStore(api, '8', HealthKind.weight);
      addTearDown(history.dispose);
      await history.reload();
      expect(history.rows.length, 2);
      await history.reload(2);
      expect(history.rows.single['id'], 1);
      expect(
        api.healthReads,
        contains('reports/weight/?child_id=8&reference=off'),
      );
      api.healthFailure = const ApiException(500);
      await history.reload(1);
      expect(history.page, 2);
      api.healthFailure = null;
      api.healthView = false;
      await history.reload();
      expect(history.rows, isEmpty);
      expect(history.figure, isNull);
    },
  );
  test(
    'chart ignores invalid values and orders calendar dates without parsing formatted quantities',
    () {
      final points = healthPoints({
        'x': ['2026-12-02', '2026-12-01', 'bad', '2026-12-03'],
        'y': [6.2, 5.9, 5.0, 'NaN'],
      });
      expect(points.map((p) => p.value), [5.9, 6.2]);
    },
  );
}
