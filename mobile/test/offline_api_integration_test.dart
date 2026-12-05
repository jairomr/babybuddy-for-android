import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/countdowns/countdown_store.dart';
import 'api_integration_test.dart' show MemoryStorage;

class OfflineContractApi extends BabyBuddyApi {
  OfflineContractApi(super.address);
  bool unavailable = false;
  bool loseResponse = false;
  @override
  Future<Map<String, dynamic>> requestDirect(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
    String? operationKey,
    String? baseRevision,
  }) async {
    if (unavailable) throw const ApiException(0);
    final result = await super.requestDirect(
      path,
      json: json,
      form: form,
      operationKey: operationKey,
      baseRevision: baseRevision,
    );
    if (loseResponse && operationKey != null) {
      loseResponse = false;
      throw const ApiException(0, uncertain: true);
    }
    return result;
  }
}

void main() {
  const address = String.fromEnvironment('API_TEST_URL');
  test(
    'real API restores offline care, preserves times and recovers a committed response',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'offline-contract-',
      );
      final storage = MemoryStorage();
      var api = OfflineContractApi(address);
      await api.login('mobile-test', 'mobile-test-only');
      expect(api.offlineSyncVersion, 1);
      final session = api.exportSession();
      final databasePath = '${directory.path}/offline.sqlite';
      await api.enableOffline(databasePath: databasePath);
      var store = ApiCareStore(api, storage: storage);
      await store.initialize();
      final child = store.childNames.entries
          .firstWhere((e) => e.value == 'Test Child')
          .key;
      await store.selectChild(child);
      await store.prepareOffline();
      api.unavailable = true;
      await store.reload();
      expect(api.offline!.disconnected, true);
      store.draft(CareKind.diaper)
        ..wet = true
        ..solid = true
        ..color = 'green'
        ..rashSeverity = 'moderate'
        ..notes = 'offline contract diaper';
      await store.save(CareKind.diaper);
      expect(
        store.entries.any(
          (e) => e.notes == 'offline contract diaper' && e.pending,
        ),
        true,
      );
      await store.start(CareKind.feeding);
      final started = store.startedAt(CareKind.feeding);
      expect(started, isNotNull);
      store.draft(CareKind.feeding)
        ..food = Food.breastMilk
        ..method = FeedingMethod.right
        ..notes = 'offline contract feeding';
      await store.save(CareKind.feeding);
      expect(store.startedAt(CareKind.feeding), isNull);
      expect(api.offline!.pending, hasLength(3));
      final original =
          jsonDecode(
                (api.offline!.pending.first['payload'] as Map)['form']['values']
                    as String,
              )
              as Map;
      expect(original['rash_severity'], 'moderate');
      store.dispose();
      await api.offline!.shutdown();
      api.offline = null;
      api.close();
      api = OfflineContractApi(address)
        ..importSession(session)
        ..unavailable = true;
      await api.enableOffline(databasePath: databasePath, disconnected: true);
      store = ApiCareStore(api, storage: storage);
      await store.initialize();
      await store.selectChild(child);
      expect(
        store.entries.any(
          (e) => e.notes == 'offline contract diaper' && e.pending,
        ),
        true,
      );
      expect(store.startedAt(CareKind.feeding), isNull);
      // Force the connection to fail after the server committed the first write.
      api.unavailable = false;
      api.loseResponse = true;
      await api.offline!.synchronize(probe: true);
      expect(api.offline!.pending, hasLength(3));
      await api.offline!.synchronize(probe: true);
      expect(api.offline!.pending, isEmpty);
      final list = await api.requestDirect(
        'workspace/resources/changes/?child_id=$child',
      );
      final matching = (list['rows'] as List)
          .where((row) => '$row'.contains('offline contract diaper'))
          .toList();
      expect(matching, hasLength(1));
      final saved = await api.requestDirect(
        'workspace/resources/changes/${matching.single['id']}/',
      );
      final values = {
        for (final f in saved['fields'] as List) f['name']: f['value'],
      };
      expect(
        DateTime.parse(saved['instants']['time'] as String).toUtc(),
        DateTime.parse(original['time'] as String).toUtc(),
      );
      expect(values['color'], 'green');
      expect(values['rash_severity'], 'moderate');
      final feedings = await api.requestDirect(
        'workspace/resources/feedings/?child_id=$child',
      );
      expect(
        (feedings['rows'] as List).where(
          (row) => '$row'.contains('offline contract feeding'),
        ),
        hasLength(1),
      );
      final timers = await api.requestDirect(
        'workspace/resources/timers/?child_id=$child&page=1',
      );
      expect(timers['rows'], isEmpty);
      store.dispose();
      await api.offline!.shutdown();
      api.offline = null;
      api.close();
      await directory.delete(recursive: true);
    },
    skip: address.isEmpty,
  );
  test(
    'real API reconciles offline dose, durable note attachment and countdown cancellation',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'offline-care-extra-',
      );
      final api = OfflineContractApi(address);
      await api.login('mobile-test', 'mobile-test-only');
      final preset = await api.requestDirect(
        'countdown-presets/',
        json: {
          'reason': 'Offline countdown fixture',
          'minutes': 5,
          'active': true,
        },
      );
      await api.enableOffline(databasePath: '${directory.path}/care.sqlite');
      final store = ApiCareStore(api, storage: MemoryStorage());
      await store.initialize();
      final child = store.childNames.entries
          .firstWhere((e) => e.value == 'Test Child')
          .key;
      await store.selectChild(child);
      await store.prepareOffline();
      final countdowns = CountdownStore(
        api,
        childId: child,
        childName: 'Test Child',
        storage: MemoryStorage(),
      );
      await countdowns.initialize();
      final dose = store.doses.firstWhere(
        (d) => !d.resolved && !d.scheduledAt.isAfter(store.clock()),
      );
      final actual = store.clock().subtract(const Duration(seconds: 1));
      api.unavailable = true;
      api.offline!.disconnected = true;
      await store.confirmDose(dose, actualTime: actual);
      expect(dose.pending, true);
      expect(dose.takenAt, isNull);
      final file = File('${directory.path}/draft.txt');
      await file.writeAsString('offline private attachment');
      await api.multipart(
        'workspace/resources/notes/',
        fields: {
          'values': [
            jsonEncode({
              'child': int.parse(child),
              'time': actual.toUtc().toIso8601String(),
              'note': 'offline attachment fixture',
              'tags': '',
            }),
          ],
        },
        files: [
          ApiUpload(
            path: file.path,
            name: 'care.txt',
            size: await file.length(),
          ),
        ],
      );
      await file.delete();
      await countdowns.start(
        countdowns.presets.firstWhere((p) => p.id == preset['id']),
      );
      final timer = countdowns.items.first;
      await countdowns.cancel(timer);
      expect(countdowns.items, isEmpty);
      expect(api.offline!.pending, hasLength(4));
      api.unavailable = false;
      await api.offline!.synchronize(probe: true);
      expect(api.offline!.pending, isEmpty);
      await store.reload();
      final recorded = store.doses.firstWhere((d) => d.id == dose.id);
      expect(recorded.pending, false);
      expect(recorded.takenAt!.toUtc(), actual.toUtc());
      final notes = await api.requestDirect(
        'workspace/resources/notes/?child_id=$child',
      );
      final saved = (notes['rows'] as List).firstWhere(
        (r) => '$r'.contains('offline attachment fixture'),
      );
      final detail = await api.requestDirect(
        'workspace/resources/notes/${saved['id']}/',
      );
      expect(detail['attachments'], hasLength(1));
      final downloaded = '${directory.path}/download.txt';
      await api.downloadAttachment(
        detail['attachments'][0]['url'] as String,
        downloaded,
      );
      expect(
        await File(downloaded).readAsString(),
        'offline private attachment',
      );
      final history = await api.requestDirect(
        'countdowns/?child_id=$child&status=history&page=1',
      );
      final cancelled = (history['items'] as List).firstWhere(
        (r) => r['preset_id'] == preset['id'],
      );
      expect(cancelled['status'], 'cancelled');
      expect(
        DateTime.parse(cancelled['started_at'] as String).toUtc(),
        timer.started.toUtc(),
      );
      countdowns.dispose();
      store.dispose();
      await api.offline!.shutdown();
      api.offline = null;
      api.close();
      await directory.delete(recursive: true);
    },
    skip: address.isEmpty,
  );
}
