import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/reminders/care_gap_store.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';
import 'package:babybuddy_mobile/core/network/care_records.dart';
import 'support/countdown_fakes.dart';
import 'support/summary_fakes.dart';
import 'reminders_test.dart' show CountdownReminderApi;

class SaveApi extends SummaryFakeApi {
  bool reject = true;
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path.startsWith('workspace/forms/')) return {'fields': []};
    if (path == 'workspace/resources/changes/' && !reject) return {'id': 1};
    throw const ApiException(0);
  }
}

void main() {
  test(
    'profile overrides local values, removes revoked children and retains anchors',
    () async {
      final api = SummaryFakeApi();
      addTearDown(api.close);
      final service = ReminderService(api, storage: CountdownMemoryStorage());
      await service.gaps.update(
        (data) => data.addAll({
          '7': {
            'feedingMinutes': 99,
            'feedingEnabled': true,
            'feedingLast': '2026-11-30T10:00:00Z',
          },
          '8': {'diaperEnabled': true, 'diaperMinutes': 30},
        }),
      );
      await service.updateProfiles([
        {
          'id': 7,
          'name': 'Child',
          'feeding_interval_minutes': 180,
          'diaper_daily_target': 7,
        },
      ]);
      final values = await service.gaps.read();
      expect(values.keys, ['7']);
      expect(values['7']['feedingMinutes'], 180);
      expect(values['7']['diaperMinutes'], 1440 / 7);
      expect(values['7']['feedingLast'], '2026-11-30T10:00:00Z');
      await service.updateProfiles([
        {'id': 7, 'name': 'Child'},
      ]);
      expect((await service.gaps.read())['7']['feedingEnabled'], false);
      expect((await service.gaps.read())['7']['diaperMinutes'], isNull);
    },
  );
  test('daily target retains fractional interval in alarm deadline', () {
    final now = DateTime.utc(2026, 11, 30);
    final plan = careGapPlan(
      {
        '7': {
          ...childGapSettings({'diaper_daily_target': 7}),
          'diaperLast': now.toIso8601String(),
        },
      },
      scope: 's',
      serverNow: now,
      deviceNow: now,
    );
    expect(
      plan.single['at'],
      now
          .add(
            Duration(microseconds: (Duration.microsecondsPerDay / 7).round()),
          )
          .millisecondsSinceEpoch,
    );
  });

  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'only an acknowledged save resets the alert, even when the following read fails',
    () async {
      final api = SaveApi();
      addTearDown(api.close);
      final care = ApiCareStore(api, storage: CountdownMemoryStorage())
        ..childId = '7';
      addTearDown(care.dispose);
      final old = DateTime.now()
          .subtract(const Duration(hours: 2))
          .toUtc()
          .toIso8601String();
      await care.reminders.gaps.update(
        (data) => data['7'] = {
          'diaperEnabled': true,
          'diaperMinutes': 120,
          'diaperLast': old,
        },
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            ReminderService.channel,
            (call) async => throw PlatformException(code: 'unavailable'),
          );
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(ReminderService.channel, null),
      );
      await expectLater(
        care.save(CareKind.diaper),
        throwsA(isA<ApiException>()),
      );
      expect((await care.reminders.gaps.read())['7']['diaperLast'], old);
      api.reject = false;
      await care.save(CareKind.diaper);
      expect((await care.reminders.gaps.read())['7']['diaperLast'], isNot(old));
      expect(care.reminders.error, isNotNull);
    },
  );
  test(
    'preferences default empty, persist independently by account and child',
    () async {
      final storage = CountdownMemoryStorage();
      final store = CareGapStore(storage, 'server|user');
      expect(await store.read(), isEmpty);
      await Future.wait([
        store.update(
          (data) => data['7'] = {'feedingEnabled': true, 'feedingMinutes': 120},
        ),
        store.update(
          (data) => data['8'] = {'diaperEnabled': true, 'diaperMinutes': 90},
        ),
      ]);
      expect((await CareGapStore(storage, 'server|user').read()).length, 2);
      expect(await CareGapStore(storage, 'server|other').read(), isEmpty);
    },
  );
  test(
    'alarm uses completion plus interval, corrects clock and needs a baseline',
    () {
      final now = DateTime.utc(2026, 11, 30, 12);
      final children = {
        '7': <String, dynamic>{
          'name': 'Test',
          'feedingEnabled': true,
          'feedingMinutes': 120,
          'feedingLast': now
              .subtract(const Duration(minutes: 30))
              .toIso8601String(),
          'diaperEnabled': true,
          'diaperMinutes': 90,
        },
      };
      List<Map<String, dynamic>> plan() => careGapPlan(
        children,
        scope: 's',
        serverNow: now,
        deviceNow: now.subtract(const Duration(minutes: 5)),
      );
      final first = plan().single;
      expect(
        first['at'],
        now.add(const Duration(minutes: 85)).millisecondsSinceEpoch,
      );
      expect(first['kind'], 'feeding_gap');
      expect(plan().single['key'], first['key']);
      children['7']!['feedingLast'] = now.toIso8601String();
      expect(plan().single['key'], isNot(first['key']));
      children['7']!['feedingEnabled'] = false;
      expect(plan(), isEmpty);
    },
  );
  test(
    'latest feeding uses greatest completion even with an earlier start',
    () async {
      final api = SummaryFakeApi();
      addTearDown(api.close);
      api.activities.add(
        summaryActivity(
          'long',
          'feedings',
          DateTime(2026, 11, 30, 7),
          end: DateTime(2026, 11, 30, 9),
        ),
      );
      api.activities.add(
        summaryActivity(
          'active',
          'feedings',
          DateTime(2026, 11, 30, 11),
          ongoing: true,
        ),
      );
      expect(
        await latestCareRecord(api, '7', 'feedings', summaryNow),
        DateTime(2026, 11, 30, 9),
      );
    },
  );
  test('older feeding completions search every history page', () async {
    final api = SummaryFakeApi();
    addTearDown(api.close);
    api.activities.add(
      summaryActivity(
        'old',
        'feedings',
        DateTime(2026, 11, 29, 23),
        end: DateTime(2026, 11, 30, 9),
      ),
    );
    expect(
      await latestCareRecord(api, '7', 'feedings', summaryNow, activities: []),
      DateTime(2026, 11, 30, 9),
    );
    expect(api.requests.any((p) => p.endsWith('page=2')), true);
  });
  test(
    'confirmed care resets only its own anchor and invalidates a stale refresh',
    () async {
      final api = CountdownReminderApi()
        ..delayedAgenda = Completer<Map<String, dynamic>>();
      addTearDown(api.close);
      final service = ReminderService(api, storage: CountdownMemoryStorage());
      final now = DateTime.now().toUtc();
      await service.gaps.update(
        (data) => data['7'] = {
          'feedingEnabled': true,
          'feedingMinutes': 60,
          'feedingLast': now
              .subtract(const Duration(hours: 2))
              .toIso8601String(),
          'diaperEnabled': true,
          'diaperMinutes': 120,
          'diaperLast': now
              .subtract(const Duration(hours: 1))
              .toIso8601String(),
        },
      );
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(ReminderService.channel, (call) async {
            calls.add(call);
            if (call.method == 'status') {
              return {'enabled': true, 'allowed': true};
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(ReminderService.channel, null),
      );
      final refresh = service.sync();
      await Future<void>.delayed(Duration.zero);
      await service.recordCare('7', 'feedings', now, serverNow: now);
      api.delayedAgenda!.complete({
        'server_now': now.toIso8601String(),
        'events': [],
        'doses': [],
      });
      await refresh;
      expect(calls.where((c) => c.method == 'replace'), isEmpty);
      final items =
          (calls.lastWhere((c) => c.method == 'replaceCareGaps').arguments
                  as Map)['items']
              as List;
      expect(items.length, 2);
      expect(
        (await service.gaps.read())['7']['diaperLast'],
        now.subtract(const Duration(hours: 1)).toIso8601String(),
      );
      expect(
        items.first['at'],
        closeTo(now.add(const Duration(hours: 1)).millisecondsSinceEpoch, 1000),
      );
    },
  );
}
