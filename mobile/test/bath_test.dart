import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/baths/bath_store.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'support/bath_fakes.dart';

void main() {
  late BathFakeApi api;
  late BathMemoryStorage storage;
  late BathStore store;
  setUp(() {
    api = BathFakeApi();
    storage = BathMemoryStorage();
    store = BathStore(api, '7', storage: storage, clock: () => bathNow);
  });
  tearDown(() {
    store.dispose();
    api.close();
  });
  test('loads history, scopes drafts, saves time and optional notes', () async {
    await store.initialize();
    expect(store.canAdd, isTrue);
    expect(store.latestAt, bathNow.subtract(const Duration(hours: 2)));
    store.update(
      text: '  Observed  ',
      time: bathNow.subtract(const Duration(days: 1)),
    );
    await store.persist();
    final recovered = BathStore(
      api,
      '7',
      storage: storage,
      clock: () => bathNow,
    );
    await recovered.initialize();
    expect(recovered.notes, '  Observed  ');
    recovered.dispose();
    expect(await store.save(), isTrue);
    expect(api.writes.single['notes'], 'Observed');
    expect(api.writes.single['child'], 7);
    expect(api.writes.single.containsKey('duration'), isFalse);
    expect(await storage.read(store.draftKey), isNull);
    expect(await store.save(), isTrue);
    expect(api.writes.last['notes'], '');
    await store.history(2);
    expect(store.page, 2);
  });
  test('missing feature, permissions, empty and future validation', () async {
    api.supported = false;
    await store.initialize();
    expect(store.supported, isFalse);
    expect(await store.save(), isFalse);
    await store.history(1);
    api.supported = true;
    api.empty = true;
    await store.initialize();
    expect(store.latestAt, isNull);
    store.update(time: bathNow.add(const Duration(hours: 1)));
    expect(await store.save(), isFalse);
    expect(api.writes, isEmpty);
    store.occurredAt = null;
    expect(await store.save(), isFalse);
    api.canAdd = false;
    await store.initialize();
    expect(await store.save(), isFalse);
  });
  test(
    'uncertain responses persist, block repeat and allow explicit recovery',
    () async {
      await store.initialize();
      api.writeFailure = const ApiException(0, uncertain: true);
      expect(await store.save(), isFalse);
      expect(store.uncertain, isTrue);
      store.update(text: 'ignored');
      expect(store.notes, '');
      expect(await store.save(), isFalse);
      await store.initialize();
      expect(store.uncertain, isTrue);
      await store.acknowledgeMissing();
      expect(store.uncertain, isFalse);
      api.writeFailure = const ApiException(422);
      expect(await store.save(), isFalse);
      expect(store.uncertain, isFalse);
      api.writeFailure = null;
      expect(await store.save(), isTrue);
    },
  );
  test(
    'read and storage failures keep state and successful save remains successful',
    () async {
      api.failure = const ApiException(403);
      await store.initialize();
      expect(store.error, isNotNull);
      api.failure = null;
      await store.initialize();
      api.failure = const ApiException(500);
      await store.history(2);
      expect(store.page, 1);
      expect(store.rows, isNotEmpty);
      storage.failDelete = true;
      expect(await store.save(), isTrue);
      expect(store.error, isNotNull);
      api.failure = null;
      storage.failWrite = true;
      store.update(text: 'Retained');
      await Future<void>.delayed(Duration.zero);
      expect(store.error, isNotNull);
      expect(await store.save(), isFalse);
    },
  );
  test('blocks concurrent saves, handles disposal during request', () async {
    await store.initialize();
    api.pending = Completer<void>();
    final saving = store.save();
    await Future<void>.delayed(Duration.zero);
    expect(await store.save(), isFalse);
    await store.history(2);
    store.update(text: 'ignored');
    expect(store.notes, '');
    api.pending!.complete();
    expect(await saving, isTrue);
    final other = BathStore(api, '7', storage: storage, clock: () => bathNow);
    final load = other.initialize();
    other.dispose();
    await load;
  });
}
