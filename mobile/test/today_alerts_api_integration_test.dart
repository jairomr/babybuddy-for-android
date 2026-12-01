import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/alerts/today_alerts_store.dart';
import 'support/countdown_fakes.dart';

void main() {
  const address = String.fromEnvironment('API_TEST_URL');
  test(
    'isolated API retains previous-month pending doses until acknowledged',
    () async {
      final api = BabyBuddyApi(address);
      addTearDown(api.close);
      await api.login('mobile-test', 'mobile-test-only');
      final child =
          ((await api.request('dashboard/'))['children'] as List).first;
      final id = '${child['id']}';
      final now = DateTime.parse(
        (await api.request('upcoming/?dose_days=1'))['server_now'] as String,
      );
      await api.request(
        'workspace/resources/treatments/',
        form: {
          'values': jsonEncode({
            'child': child['id'],
            'name': 'Old synthetic alert',
            'dosage': '1',
            'dosage_unit': 'ml',
            'start': now.subtract(const Duration(days: 40)).toIso8601String(),
            'end': now.subtract(const Duration(days: 35)).toIso8601String(),
            'time_zone': 'UTC',
            'interval_minutes': 1440,
            'daily_times': '',
            'instructions': '',
            'cancelled': false,
          }),
        },
      );
      final alerts = TodayAlertsStore(api, id, clock: () => now);
      addTearDown(alerts.dispose);
      await alerts.refresh();
      expect(alerts.error, isNull);
      final old = alerts.doses.firstWhere(
        (dose) => dose.title == 'Old synthetic alert',
      );
      expect(doseNeedsAttention(old, id, now), true);
      expect(
        old.scheduledAt.isBefore(now.subtract(const Duration(days: 30))),
        true,
      );
      final care = ApiCareStore(api, storage: CountdownMemoryStorage())
        ..childId = id;
      addTearDown(care.dispose);
      await care.confirmDose(old);
      expect(old.takenAt, isNotNull);
      await alerts.refresh();
      expect(alerts.error, isNull);
      expect(alerts.doses.any((dose) => dose.id == old.id), false);
      final skipped = alerts.doses.firstWhere(
        (dose) => dose.title == 'Old synthetic alert',
      );
      expect(skipped.canSkip, true);
      await care.skipDose(skipped);
      expect(skipped.skippedAt, isNotNull);
      expect(skipped.takenAt, isNull);
      await alerts.refresh();
      expect(alerts.error, isNull);
      expect(alerts.doses.any((dose) => dose.id == skipped.id), false);
      final calendar = await api.request(
        'calendar/?year=${skipped.scheduledAt.year}&month=${skipped.scheduledAt.month}&child_id=$id',
      );
      final history = (calendar['days'] as List)
          .expand((day) => day['doses'] as List)
          .firstWhere((row) => row['id'] == skipped.id);
      expect(history['status'], 'skipped');
      expect(history['taken_at'], isNull);
      expect(history['can_confirm'], false);
    },
    skip: address.isEmpty ? 'Requires isolated Docker backend' : false,
  );
}
