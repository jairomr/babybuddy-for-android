import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/countdowns/countdown_store.dart';
import 'support/countdown_fakes.dart';

class LostStartApi extends BabyBuddyApi {
  LostStartApi(super.address);
  bool loseStart = false;
  final requests = <String>[];
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path == 'countdowns/start/') {
      requests.add(json!['request_id'] as String);
    }
    final result = await super.request(path, json: json, form: form);
    if (path == 'countdowns/start/' && loseStart) {
      loseStart = false;
      throw const ApiException(0, uncertain: true);
    }
    return result;
  }
}

void main() {
  const address = String.fromEnvironment('API_TEST_URL');
  test(
    'Django countdown: reusable preset, retry, completion, notes, cancel and permissions',
    () async {
      final api = LostStartApi(address);
      addTearDown(api.close);
      await api.login('mobile-test', 'mobile-test-only');
      final children = await api.request('dashboard/');
      final child = '${children['children'][0]['id']}';
      final storage = CountdownMemoryStorage();
      final store = CountdownStore(
        api,
        childId: child,
        childName: 'Test',
        storage: storage,
      );
      addTearDown(store.dispose);
      await store.initialize();
      await store.savePreset(
        reason: 'Arroto fixture',
        minutes: 1,
        active: true,
      );
      final preset = store.presets.firstWhere(
        (v) => v.reason == 'Arroto fixture',
      );
      api.loseStart = true;
      await expectLater(store.start(preset), throwsA(isA<ApiException>()));
      final restarted = CountdownStore(
        api,
        childId: child,
        childName: 'Test',
        storage: storage,
      );
      addTearDown(restarted.dispose);
      await restarted.initialize();
      await restarted.start(preset);
      expect(api.requests.first, api.requests.last);
      expect(
        restarted.items.where((v) => v.reason == 'Arroto fixture'),
        hasLength(1),
      );
      final started = restarted.items.firstWhere(
        (v) => v.reason == 'Arroto fixture',
      );
      final deadline = DateTime.now().add(const Duration(seconds: 80));
      Map<String, dynamic> result;
      do {
        await Future<void>.delayed(const Duration(seconds: 2));
        result = await api.request('countdowns/${started.id}/');
      } while (result['status'] == 'running' &&
          DateTime.now().isBefore(deadline));
      expect(result['status'], 'completed');
      await restarted.refresh(status: 'history', nextPage: 1);
      final finished = restarted.items.firstWhere((v) => v.id == started.id);
      await restarted.saveNotes(finished, 'Synthetic observation');
      expect(
        restarted.items.firstWhere((v) => v.id == started.id).notes,
        'Synthetic observation',
      );
      await expectLater(
        restarted.saveNotes(finished, 'Stale overwrite'),
        throwsA(isA<ApiException>()),
      );
      await restarted.start(preset);
      expect(api.requests.last, isNot(api.requests.first));
      final active = restarted.items.firstWhere((v) => v.status == 'running');
      await restarted.cancel(active);
      final cancelled = await api.request('countdowns/${active.id}/');
      expect(cancelled['status'], 'cancelled');
      await restarted.savePreset(
        preset: preset,
        reason: preset.reason,
        minutes: 2,
        active: false,
      );
      expect(
        restarted.presets.firstWhere((v) => v.id == preset.id).active,
        isFalse,
      );
      final viewer = BabyBuddyApi(address);
      addTearDown(viewer.close);
      await viewer.login('mobile-viewer', 'mobile-viewer-only');
      final visible = await viewer.request('countdowns/?child_id=$child');
      expect(visible['can_start'], isFalse);
      await expectLater(
        viewer.request(
          'countdowns/start/',
          json: {
            'preset_id': preset.id,
            'child_id': int.parse(child),
            'request_id': '23233153-f837-4826-b75a-9c48d16c6c1e',
          },
        ),
        throwsA(isA<ApiException>()),
      );
    },
    timeout: const Timeout(Duration(minutes: 3)),
    skip: address.isEmpty
        ? 'Requires isolated Docker backend and countdown worker'
        : false,
  );
}
