import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/events/events_store.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';

void main() {
  const address = String.fromEnvironment('API_TEST_URL');
  test(
    'isolated API: create, edit, agenda, reminder removal on cancellation and permissions',
    () async {
      final api = BabyBuddyApi(address);
      addTearDown(api.close);
      await api.login('mobile-test', 'mobile-test-only');
      final child =
          ((await api.request('dashboard/'))['children'] as List).first['id'];
      final store = EventsStore(api, '$child');
      final now = DateTime.now().toUtc();
      final start = now.add(const Duration(hours: 2));
      final values = <String, dynamic>{
        'child': child,
        'title': 'Synthetic appointment',
        'start': start.toIso8601String(),
        'end': '',
        'location': 'Test clinic',
        'notes': 'Synthetic data only',
        'cancelled': false,
      };
      await store.save(values);
      await store.load(start);
      final entry = store.entries.singleWhere(
        (r) => r.title == 'Synthetic appointment',
      );
      final form = await store.form(entry.id);
      expect(form['can_change'], isTrue);
      final data = await api.request('upcoming/?dose_days=3');
      expect(
        reminderPlan(
          data,
          scope: 'test',
          deviceNow: now,
        ).any((r) => r['title'] == values['title']),
        isTrue,
      );
      values['title'] = 'Updated appointment';
      await store.save(values, id: entry.id);
      await store.load(start);
      expect(
        store.entries.any((r) => r.title == 'Updated appointment'),
        isTrue,
      );
      values['cancelled'] = true;
      await store.save(values, id: entry.id);
      final after = await api.request('upcoming/?dose_days=3');
      expect(
        reminderPlan(
          after,
          scope: 'test',
          deviceNow: now,
        ).any((r) => r['title'] == 'Updated appointment'),
        isFalse,
      );
      await api.logout();
      await api.login('mobile-viewer', 'mobile-viewer-only');
      await store.load(start);
      expect(store.canAdd, isFalse);
      await expectLater(
        store.save(values),
        throwsA(isA<ApiException>().having((e) => e.status, 'forbidden', 403)),
      );
    },
    skip: address.isEmpty ? 'Requires isolated API_TEST_URL on Jatoba' : false,
  );
}
