import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';
import 'live_feeding_reminders_test.dart' show LiveReminderApi;
import 'support/countdown_fakes.dart';

class LiveDiaperApi extends LiveReminderApi {
  late DateTime changedAt = now.subtract(const Duration(minutes: 5));
  @override
  List<Map<String, dynamic>> get children => [
    for (final child in super.children)
      {
        ...child,
        if (child['id'] == 7) 'diaper_interval_minutes': 90,
        if (child['id'] == 8) 'diaper_daily_target': 8,
      },
  ];
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path.startsWith('workspace/history/') && json == null && form == null) {
      final query = Uri.parse(path).queryParameters;
      final row = {
        'id': 'changes:1',
        'child_id': int.parse(query['child_id']!),
        'kind': 'changes',
        'label': 'changes',
        'at': changedAt.toIso8601String(),
        'duration_seconds': 0,
        'notes': '',
        'details': [],
      };
      if (query['kind'] == 'changes') {
        requests.add(path);
        return {
          'records': [row],
          'count': 1,
          'page_size': 20,
        };
      }
      final result = await super.request(path);
      return {
        ...result,
        'records': [...result['records'] as List, row],
        'count': 2,
      };
    }
    return super.request(path, json: json, form: form);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LiveDiaperApi api;
  late ReminderService service;
  late List<MethodCall> calls;
  setUp(() {
    api = LiveDiaperApi();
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
  List<dynamic> items(MethodCall call) =>
      (call.arguments as Map)['items'] as List;
  void expectCurrent(List<dynamic> plan) {
    final diapers = plan.where((r) => r['kind'] == 'diaper_gap').toList();
    expect(diapers, hasLength(2));
    for (final row in diapers) {
      final minutes = (row['key'] as String).contains('|diaper_gap|7|')
          ? 90
          : 180;
      expect(row['key'], contains(api.changedAt.toIso8601String()));
      expect(
        row['at'],
        closeTo(
          api.changedAt.add(Duration(minutes: minutes)).millisecondsSinceEpoch,
          1000,
        ),
      );
    }
    expect(plan.where((r) => r['kind'] == 'feeding_gap'), hasLength(2));
  }

  test(
    'both accounts replace diaper alerts before displaying the new change, with interval and daily target',
    () async {
      for (final account in ['caregiver-a', 'caregiver-b']) {
        api.username = account;
        final care = ApiCareStore(api, storage: CountdownMemoryStorage())
          ..childId = '7';
        api.changedAt = api.now.subtract(const Duration(hours: 4));
        await care.reload();
        calls.clear();
        api.changedAt = api.now.subtract(const Duration(minutes: 5));
        var observed = false;
        void observe() {
          expect(
            care.entries
                .singleWhere((r) => r.resource == 'changes')
                .time
                .toUtc(),
            api.changedAt,
          );
          final plans = calls.where((c) => c.method == 'replaceCareGaps');
          expect(plans, isNotEmpty);
          for (final call in plans) {
            expectCurrent(items(call));
            expect(
              items(
                call,
              ).every((r) => (r['key'] as String).contains('|$account|')),
              isTrue,
            );
          }
          observed = true;
        }

        care.addListener(observe);
        await care.reload();
        expect(observed, isTrue);
        care.removeListener(observe);
        care.dispose();
      }
    },
  );
  test('diaper alarms update despite unrelated agenda failure', () async {
    api.failAgenda = true;
    await service.syncQuietly();
    expect(service.error, isNotNull);
    expectCurrent(
      items(calls.singleWhere((c) => c.method == 'replaceCareGaps')),
    );
  });
  test(
    'older synchronization cannot restore the previous diaper deadline',
    () async {
      final delayed = Completer<Map<String, dynamic>>();
      api.agenda = delayed;
      api.changedAt = api.now.subtract(const Duration(hours: 4));
      final old = service.sync();
      while (api.agendaReads == 0) {
        await Future<void>.delayed(Duration.zero);
      }
      api.changedAt = api.now;
      await service.updateProfiles(
        api.children,
        serverNow: api.now,
        refreshRecords: true,
      );
      final latest = service.sync();
      api.agenda = null;
      delayed.complete(api.upcoming);
      await Future.wait([old, latest]);
      expect(api.agendaReads, 2);
      expectCurrent(items(calls.singleWhere((c) => c.method == 'replace')));
    },
  );
}
