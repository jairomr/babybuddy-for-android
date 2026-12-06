import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'support/countdown_fakes.dart';

class LiveReminderApi extends BabyBuddyApi {
  LiveReminderApi() : super('https://example.invalid');
  final now = DateTime.now().toUtc();
  late DateTime end = now.subtract(const Duration(minutes: 10));
  final requests = <String>[];
  Completer<Map<String, dynamic>>? agenda;
  bool failAgenda = false;
  int agendaReads = 0;
  List<Map<String, dynamic>> get children => [
    for (final id in [7, 8])
      {'id': id, 'name': 'Child $id', 'feeding_interval_minutes': 120},
  ];
  Map<String, dynamic> get upcoming => {
    'server_now': now.toIso8601String(),
    'events': [],
    'doses': [],
  };
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (json != null || form != null) throw StateError('Read-only sync');
    requests.add(path);
    if (path == 'dashboard/') {
      return {'children': children, 'server_now': now.toIso8601String()};
    }
    if (path.startsWith('activity-charts/')) {
      return {
        'activities': [
          {
            'kind': 'feedings',
            'start_at': end
                .subtract(const Duration(minutes: 20))
                .toIso8601String(),
            'end_at': end.toIso8601String(),
            'ongoing': false,
          },
          {
            'kind': 'feedings',
            'start_at': now.toIso8601String(),
            'end_at': null,
            'ongoing': true,
          },
        ],
      };
    }
    if (path.startsWith('upcoming/')) {
      agendaReads++;
      if (failAgenda) throw const ApiException(503);
      return agenda?.future ?? Future.value(upcoming);
    }
    if (path.startsWith('countdowns/')) return {'items': [], 'total': 0};
    if (path.startsWith('workspace/resources/timers/')) {
      return {'rows': [], 'count': 0, 'page_size': 20};
    }
    if (path.startsWith('workspace/history/')) {
      return {
        'records': [
          {
            'id': 'feedings:1',
            'child_id': 7,
            'kind': 'feedings',
            'label': 'feedings',
            'at': end.subtract(const Duration(minutes: 20)).toIso8601String(),
            'duration_seconds': 1200,
            'notes': '',
            'details': [],
          },
        ],
        'count': 1,
        'page_size': 20,
      };
    }
    if (path == 'diaper-inventory/alerts/') return {'alerts': []};
    throw StateError('Unexpected request: $path');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LiveReminderApi api;
  late ReminderService service;
  late List<MethodCall> calls;
  setUp(() {
    api = LiveReminderApi();
    service = ReminderService(api, storage: CountdownMemoryStorage());
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderService.channel, (call) async {
          calls.add(call);
          return call.method == 'status' ? {'enabled': true} : null;
        });
  });
  tearDown(() {
    api.close();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderService.channel, null);
  });
  List<dynamic> plans(MethodCall call) =>
      (call.arguments as Map)['items'] as List;
  test(
    'live profiles replace old feeding alarms for every child using completion',
    () async {
      await service.updateProfiles(api.children);
      await service.recordCare(
        '7',
        'feedings',
        api.now.subtract(const Duration(hours: 3)),
        serverNow: api.now,
      );
      calls.clear();
      await service.updateProfiles(
        api.children,
        serverNow: api.now,
        refreshRecords: true,
      );
      final items = plans(
        calls.singleWhere((c) => c.method == 'replaceCareGaps'),
      );
      expect(items, hasLength(2));
      for (final row in items) {
        expect(row['key'], contains(api.end.toIso8601String()));
        expect(
          row['at'],
          closeTo(
            api.end.add(const Duration(minutes: 120)).millisecondsSinceEpoch,
            1000,
          ),
        );
      }
      expect(
        api.requests.where((p) => p.startsWith('activity-charts/')),
        hasLength(2),
      );
    },
  );
  test('feeding alarms update even when the unrelated agenda fails', () async {
    api.failAgenda = true;
    await service.syncQuietly();
    expect(service.error, isA<ApiException>());
    final items = plans(
      calls.singleWhere((c) => c.method == 'replaceCareGaps'),
    );
    expect(items, hasLength(2));
    expect(
      items.every(
        (r) => (r['key'] as String).contains(api.end.toIso8601String()),
      ),
      isTrue,
    );
    expect(calls.where((c) => c.method == 'replace'), isEmpty);
  });
  test(
    'live change requests a new sync after the older flight was invalidated',
    () async {
      final delayed = Completer<Map<String, dynamic>>();
      api.agenda = delayed;
      final oldFlight = service.sync();
      while (api.agendaReads == 0) {
        await Future<void>.delayed(Duration.zero);
      }
      api.end = api.now;
      await service.updateProfiles(
        api.children,
        serverNow: api.now,
        refreshRecords: true,
      );
      final latestFlight = service.sync();
      api.agenda = null;
      delayed.complete(api.upcoming);
      await Future.wait([oldFlight, latestFlight]);
      expect(api.agendaReads, 2);
      final items = plans(calls.singleWhere((c) => c.method == 'replace'));
      expect(items.where((r) => r['kind'] == 'feeding_gap'), hasLength(2));
      expect(
        items.every(
          (r) => (r['key'] as String).contains(api.end.toIso8601String()),
        ),
        isTrue,
      );
    },
  );
  test(
    'each account updates its alarm before exposing the changed feeding on screen',
    () async {
      for (final account in ['caregiver-a', 'caregiver-b']) {
        api.username = account;
        final care = ApiCareStore(api, storage: CountdownMemoryStorage())
          ..childId = '7';
        api.end = api.now.subtract(const Duration(hours: 3));
        await care.reload();
        calls.clear();
        api.end = api.now.subtract(const Duration(minutes: 5));
        var checked = false;
        void observe() {
          final row = care.entries.single;
          expect(
            row.time.add(Duration(seconds: row.durationSeconds)).toUtc(),
            api.end,
          );
          final gaps = plans(
            calls.lastWhere((c) => c.method == 'replaceCareGaps'),
          );
          expect(gaps, hasLength(2));
          expect(
            gaps.every(
              (r) => (r['key'] as String).contains('|$account|feeding_gap|'),
            ),
            isTrue,
          );
          expect(
            gaps.every(
              (r) => (r['key'] as String).contains(api.end.toIso8601String()),
            ),
            isTrue,
          );
          checked = true;
        }

        care.addListener(observe);
        await care.reload();
        expect(checked, isTrue);
        care.removeListener(observe);
        care.dispose();
      }
    },
  );
}
