import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'diaper_cream_test.dart' show DiaperApi;
import 'support/bath_fakes.dart';
import 'support/reminder_channel.dart';

class QuietSyncApi extends DiaperApi {
  String? pausePath;
  Completer<void>? entered, release;
  bool failHistory = false;
  void pause(String path) {
    pausePath = path;
    entered = Completer<void>();
    release = Completer<void>();
  }

  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path == 'dashboard/') {
      return {
        'children': [
          {'id': 7, 'name': 'First'},
          {'id': 8, 'name': 'Second'},
        ],
      };
    }
    if (path.contains('/status/')) {
      return {
        'start_at': bathNow.toIso8601String(),
        'active': true,
        'can_convert': true,
      };
    }
    if (failHistory && path.startsWith('workspace/history/')) {
      throw const ApiException(503);
    }
    final snapshot = await super.request(path, json: json, form: form);
    if (path.startsWith('workspace/history/')) {
      for (final row in snapshot['records'] as List) {
        row['child_id'] = int.parse(
          Uri.parse(path).queryParameters['child_id']!,
        );
      }
    }
    if (pausePath != null && path.startsWith(pausePath!) && form == null) {
      pausePath = null;
      entered!.complete();
      await release!.future;
    }
    return snapshot;
  }
}

void main() {
  mockReminderChannel();
  late QuietSyncApi api;
  late ApiCareStore store;
  setUp(() async {
    api = QuietSyncApi();
    store = ApiCareStore(api, storage: BathMemoryStorage());
    await store.initialize();
  });
  tearDown(() {
    store.dispose();
    api.close();
  });

  test(
    'background reads coalesce, retain content and never mark care busy',
    () async {
      api.pause('workspace/history/');
      final first = store.reload();
      await api.entered!.future;
      final second = store.reload();
      expect(identical(first, second), isTrue);
      expect(store.busy, isFalse);
      expect(store.entries, hasLength(1));
      api.release!.complete();
      await Future.wait([first, second]);
      api.failHistory = true;
      await expectLater(store.reload(), throwsA(isA<ApiException>()));
      expect(store.entries, hasLength(1));
      expect(store.busy, isFalse);
    },
  );

  test(
    'starting a timer during refresh succeeds and stale read cannot erase it',
    () async {
      api.pause('workspace/resources/timers/');
      final refresh = store.reload();
      await api.entered!.future;
      await store.start(CareKind.feeding);
      expect(store.startedAt(CareKind.feeding), isNotNull);
      expect(api.writes, hasLength(1));
      api.release!.complete();
      await refresh;
      expect(store.startedAt(CareKind.feeding), isNotNull);
    },
  );

  test(
    'old child refresh cannot overwrite selected child or its records',
    () async {
      api.pause('workspace/history/');
      final refresh = store.reload();
      await api.entered!.future;
      await store.selectChild('8');
      api.release!.complete();
      await refresh;
      expect(store.childId, '8');
      expect(store.entries.single.childId, '8');
    },
  );
}
