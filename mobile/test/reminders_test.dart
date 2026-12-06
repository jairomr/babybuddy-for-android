import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';
import 'support/events_fakes.dart';
import 'support/countdown_fakes.dart';

class CountdownReminderApi extends EventsFakeApi {
  final pages = <String>[];
  Completer<Map<String, dynamic>>? delayedAgenda;
  Completer<Map<String, dynamic>>? delayedProfiles;
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path == 'dashboard/' && delayedProfiles != null) {
      return delayedProfiles!.future;
    }
    if (path.startsWith('activity-charts/')) return {'activities': []};
    if (path.startsWith('workspace/history/')) {
      return {'records': [], 'count': 0, 'page_size': 20};
    }
    if (path == 'dashboard/' && delayedAgenda != null) {
      return {
        'children': [
          {
            'id': 7,
            'feeding_interval_minutes': 60,
            'diaper_interval_minutes': 120,
          },
        ],
      };
    }
    if (path.startsWith('upcoming/') && delayedAgenda != null) {
      return delayedAgenda!.future;
    }
    if (path.startsWith('countdowns/')) {
      pages.add(path);
      final page = Uri.parse(path).queryParameters['page'];
      final now = DateTime.now().toUtc();
      return {
        'total': 21,
        'items': [
          for (final id in page == '1' ? List.generate(20, (i) => i) : [20])
            {
              ...activityFixture(
                status: id == 0
                    ? 'cancelled'
                    : id == 1
                    ? 'completed'
                    : 'running',
              ),
              'id': id,
              'child': 'Child $id',
              'due_at': now
                  .add(Duration(minutes: id == 1 ? -1 : 10))
                  .toIso8601String(),
            },
        ],
      };
    }
    return super.request(path, json: json, form: form);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime.utc(2026, 11, 29, 12);
  test(
    'countdown deadline uses server clock and the same identity after completion',
    () {
      final row = activityFixture();
      final first = countdownReminder(
        row,
        scope: 's',
        serverNow: countdownNow,
        deviceNow: countdownNow.subtract(const Duration(minutes: 5)),
      );
      expect(
        first['at'],
        countdownNow.add(const Duration(minutes: 15)).millisecondsSinceEpoch,
      );
      expect(first['title'], 'Arroto');
      final completed = countdownReminder(
        {...row, 'status': 'completed'},
        scope: 's',
        serverNow: countdownNow,
        deviceNow: countdownNow,
      );
      expect(completed['key'], first['key']);
      expect(completed['cancelled'], false);
      expect(
        countdownReminder(
          {...row, 'status': 'cancelled'},
          scope: 's',
          serverNow: countdownNow,
          deviceNow: countdownNow,
        )['cancelled'],
        true,
      );
    },
  );
  test(
    'full sync includes all countdown pages, recent completions and existing events',
    () async {
      final api = CountdownReminderApi();
      addTearDown(api.close);
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(ReminderService.channel, (call) async {
            calls.add(call);
            if (call.method == 'status') return {'enabled': true};
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(ReminderService.channel, null),
      );
      await ReminderService(api, storage: CountdownMemoryStorage()).sync();
      expect(api.pages, hasLength(2));
      expect(
        api.pages.every(
          (p) => p.contains('status=all') && !p.contains('child_id'),
        ),
        true,
      );
      final plan =
          (calls.singleWhere((c) => c.method == 'replace').arguments
                  as Map)['items']
              as List;
      expect(plan.where((r) => r['kind'] == 'countdowns'), hasLength(20));
      expect(plan.where((r) => r['kind'] == 'events'), hasLength(1));
      expect(plan.where((r) => r['body'] == 'Child 0'), isEmpty);
      expect(plan.where((r) => r['body'] == 'Child 1'), hasLength(1));
    },
  );
  test(
    'acknowledged countdown action invalidates an older full refresh',
    () async {
      final api = CountdownReminderApi();
      addTearDown(api.close);
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(ReminderService.channel, (call) async {
            calls.add(call);
            if (call.method == 'status') return {'enabled': true};
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(ReminderService.channel, null),
      );
      api.delayedAgenda = Completer<Map<String, dynamic>>();
      final service = ReminderService(api, storage: CountdownMemoryStorage());
      final refresh = service.sync();
      await Future<void>.delayed(Duration.zero);
      await service.updateCountdown(
        activityFixture(status: 'cancelled'),
        countdownNow,
      );
      api.delayedAgenda!.complete({
        'server_now': countdownNow.toIso8601String(),
        'events': [],
        'doses': [],
      });
      await refresh;
      expect(calls.where((c) => c.method == 'replace'), isEmpty);
      expect(
        (calls.singleWhere((c) => c.method == 'updateCountdown').arguments
            as Map)['cancelled'],
        true,
      );
    },
  );
  test(
    'medication time, event lead time, clock offset, taken and past exclusions',
    () {
      final later = now.add(const Duration(hours: 1));
      final data = {
        'server_now': now.toIso8601String(),
        'events': [eventFixture(at: later)],
        'doses': [
          eventFixture(id: 'dose', at: later),
          {
            ...eventFixture(id: 'taken', at: later),
            'taken_at': now.toIso8601String(),
          },
          eventFixture(id: 'past', at: now),
          {...eventFixture(id: 'offline', at: later), '_pending': true},
        ],
      };
      final plan = reminderPlan(
        data,
        scope: 'server/user',
        deviceNow: now.subtract(const Duration(minutes: 5)),
      );
      expect(plan, hasLength(2));
      expect(
        plan[0]['at'],
        now.add(const Duration(minutes: 40)).millisecondsSinceEpoch,
      );
      expect(
        plan[1]['at'],
        now.add(const Duration(minutes: 55)).millisecondsSinceEpoch,
      );
    },
  );
  test(
    'near event triggers once with stable identity, duplicate rows collapse',
    () {
      final event = eventFixture(at: now.add(const Duration(minutes: 5)));
      final data = {
        'server_now': now.toIso8601String(),
        'events': [event, event],
        'doses': [],
      };
      final first = reminderPlan(data, scope: 'a', deviceNow: now);
      final second = reminderPlan(
        data,
        scope: 'a',
        deviceNow: now.add(const Duration(seconds: 3)),
      );
      expect(first, hasLength(1));
      expect(
        first.single['at'],
        now.add(const Duration(seconds: 2)).millisecondsSinceEpoch,
      );
      expect(first.single['key'], second.single['key']);
      expect(
        reminderPlan(data, scope: 'other', deviceNow: now).single['key'],
        isNot(first.single['key']),
      );
    },
  );
  test(
    'disabled keeps profiles; failed refresh preserves schedule; logout clears',
    () async {
      final api = EventsFakeApi();
      addTearDown(api.close);
      final service = ReminderService(api, storage: CountdownMemoryStorage());
      final calls = <MethodCall>[];
      var enabled = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(ReminderService.channel, (call) async {
            calls.add(call);
            if (call.method == 'status') return {'enabled': enabled};
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(ReminderService.channel, null),
      );
      await service.sync();
      expect(service.error, isNull);
      enabled = true;
      api.fail = true;
      await service.syncQuietly();
      expect(service.error, isNotNull);
      expect(calls.where((c) => c.method == 'replace'), isEmpty);
      api.fail = false;
      await service.sync();
      expect(calls.where((c) => c.method == 'replace'), hasLength(1));
      expect(service.error, isNull);
      await ReminderService.clear();
      expect(calls.last.method, 'clear');
    },
  );
}
