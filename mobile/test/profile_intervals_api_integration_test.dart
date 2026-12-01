import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';
import 'support/countdown_fakes.dart';

void main() {
  const address = String.fromEnvironment('API_TEST_URL');
  test(
    'isolated profile saves drive Android interval cache',
    () async {
      final api = BabyBuddyApi(address);
      addTearDown(api.close);
      await api.login('mobile-test', 'mobile-test-only');
      final dashboard = await api.request('dashboard/');
      final child = (dashboard['children'] as List).first;
      final id = '${child['id']}';
      final service = ReminderService(api, storage: CountdownMemoryStorage());
      for (final mode in ['target', 'interval', 'off']) {
        await api.request(
          'workspace/resources/children/$id/',
          form: {
            'values': jsonEncode({
              'first_name': 'Profile Interval $id',
              'birth_date': child['birth_date'],
              'feeding_interval_minutes': mode == 'off' ? '' : 180,
              'diaper_interval_mode': mode,
              'diaper_daily_target': mode == 'target' ? 7 : '',
              'diaper_interval_minutes': mode == 'interval' ? 120 : '',
            }),
          },
        );
        await service.refreshProfiles();
        final row = (await service.gaps.read())[id];
        expect(row['feedingMinutes'], mode == 'off' ? null : 180);
        expect(
          row['diaperMinutes'],
          mode == 'target'
              ? 1440 / 7
              : mode == 'interval'
              ? 120
              : null,
        );
      }
    },
    skip: address.isEmpty ? 'Requires isolated Docker backend' : false,
  );
}
