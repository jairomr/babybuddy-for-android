import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/session/session_storage.dart';

class MemoryStorage extends SessionStorage {
  final values = <String, Map<String, dynamic>>{};
  @override
  Future<Map<String, dynamic>?> read(String key) async => values[key];
  @override
  Future<void> write(String key, Map<String, dynamic> value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

class LostResponseApi extends BabyBuddyApi {
  LostResponseApi(super.address);
  bool loseNextConfirmation = false;
  final confirmations = <Map<String, dynamic>>[];
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path.endsWith('/confirm/')) confirmations.add(Map.from(json!));
    final response = await super.request(path, json: json, form: form);
    if (path.endsWith('/confirm/') && loseNextConfirmation) {
      loseNextConfirmation = false;
      throw const ApiException(0, uncertain: true);
    }
    return response;
  }
}

void main() {
  const address = String.fromEnvironment('API_TEST_URL');
  test(
    'real isolated Django API: session, diaper color, timers, notes and dose',
    () async {
      final api = LostResponseApi(address);
      addTearDown(api.close);
      await expectLater(
        api.login('mobile-test', 'wrong'),
        throwsA(isA<ApiException>()),
      );
      await api.login('mobile-test', 'mobile-test-only');
      expect(api.username, 'mobile-test');
      final storage = MemoryStorage();
      final store = ApiCareStore(api, storage: storage);
      addTearDown(store.dispose);
      await store.initialize();
      final child = store.childNames.entries
          .firstWhere((e) => e.value == 'Test Child')
          .key;
      await store.selectChild(child);
      final diaper = store.draft(CareKind.diaper);
      diaper.wet = true;
      diaper.solid = true;
      diaper.color = 'green';
      diaper.notes = 'mobile contract fixture';
      await store.save(CareKind.diaper);
      final changes = await api.request(
        'workspace/resources/changes/?child_id=$child',
      );
      final saved = await api.request(
        'workspace/resources/changes/${changes['rows'][0]['id']}/',
      );
      final fields = {
        for (final f in saved['fields'] as List) f['name']: f['value'],
      };
      expect(fields['color'], 'green');
      expect(fields['wet'], true);
      expect(fields['solid'], true);
      expect(
        store.entries.any((e) => e.notes == 'mobile contract fixture'),
        isTrue,
      );
      expect(store.draft(CareKind.diaper).color, isEmpty);

      // Invalid form must keep the draft, and produce no optimistic entry.
      store.draft(CareKind.diaper)
        ..wet = true
        ..color = 'not-a-color';
      await expectLater(
        store.save(CareKind.diaper),
        throwsA(isA<ApiException>()),
      );
      expect(store.draft(CareKind.diaper).color, 'not-a-color');
      store.draft(CareKind.diaper).color = '';

      await store.start(CareKind.feeding);
      final start = store.startedAt(CareKind.feeding);
      expect(start, isNotNull);
      await store.start(CareKind.feeding);
      expect(store.startedAt(CareKind.feeding), start);
      final restarted = ApiCareStore(api, storage: storage);
      addTearDown(restarted.dispose);
      await restarted.initialize();
      await restarted.selectChild(child);
      expect(restarted.startedAt(CareKind.feeding), start);
      store.draft(CareKind.feeding)
        ..food = Food.breastMilk
        ..method = FeedingMethod.right
        ..notes = 'feeding fixture';
      await store.save(CareKind.feeding);
      expect(store.startedAt(CareKind.feeding), isNull);
      expect(
        store.entries.any(
          (e) => e.kind == CareKind.feeding && e.notes == 'feeding fixture',
        ),
        isTrue,
      );
      store.draft(CareKind.note).notes = 'note fixture';
      await store.save(CareKind.note);
      expect(store.entries.any((e) => e.notes == 'note fixture'), isTrue);
      for (final kind in [
        CareKind.sleep,
        CareKind.tummyTime,
        CareKind.pumping,
      ]) {
        await store.start(kind);
        if (kind == CareKind.pumping) store.draft(kind).amount = '10,5';
        await store.save(kind);
        expect(store.startedAt(kind), isNull);
        expect(store.entries.any((e) => e.kind == kind), isTrue);
      }
      final dose = store.doses.firstWhere(
        (d) => d.canConfirm && d.takenAt == null,
      );
      await store.confirmDose(dose, allowEarly: true);
      expect(dose.takenAt, isNotNull);
      await expectLater(store.confirmDose(dose), throwsA(isA<ApiException>()));
      await store.reload();
      expect(store.doses.firstWhere((d) => d.id == dose.id).takenAt, isNotNull);
      final retryDose = store.doses.firstWhere(
        (d) => d.canConfirm && d.takenAt == null,
      );
      final beforeRetry = await api.request(
        'workspace/resources/medication/?child_id=$child',
      );
      api.loseNextConfirmation = true;
      await expectLater(
        store.confirmDose(retryDose, allowEarly: true),
        throwsA(isA<ApiException>()),
      );
      expect(retryDose.takenAt, isNull);
      // Retry must keep the original intent even if a UI time was changed.
      await store.confirmDose(
        retryDose,
        actualTime: DateTime.now().subtract(const Duration(minutes: 2)),
        allowEarly: true,
      );
      expect(
        api.confirmations.last,
        api.confirmations[api.confirmations.length - 2],
      );
      expect(retryDose.takenAt, isNotNull);
      final rows = await api.request(
        'workspace/resources/medication/?child_id=$child',
      );
      expect(rows['count'], (beforeRetry['count'] as int) + 1);
      final other = store.childNames.keys.firstWhere((id) => id != child);
      await store.selectChild(other);
      expect(store.entries, isEmpty);
      expect(store.doses, isEmpty);
      final restored = BabyBuddyApi(address)
        ..importSession(api.exportSession());
      addTearDown(restored.close);
      expect(await restored.session(), isTrue);
      await api.logout();
      expect(await restored.session(), isFalse);
    },
    skip: address.isEmpty
        ? 'Requires disposable API_TEST_URL on Jatoba Docker network'
        : false,
  );
}
