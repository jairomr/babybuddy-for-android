import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/events/events_store.dart';
import 'package:babybuddy_mobile/features/alerts/today_alerts_store.dart';
import 'package:babybuddy_mobile/features/custom_activities/activity_store.dart';
import 'support/navigation_fakes.dart' show NavigationMemoryStorage;

void main() {
  const address = String.fromEnvironment('API_TEST_URL');
  test(
    'real calendar, event alert cancellation and per-child custom activity lifecycle',
    () async {
      final api = BabyBuddyApi(address);
      addTearDown(api.close);
      await api.login('mobile-test', 'mobile-test-only');
      final child =
          ((await api.request('dashboard/'))['children'] as List).first;
      final id = '${child['id']}';
      final now = DateTime.parse(
        (await api.request('upcoming/'))['server_now'] as String,
      ).toLocal();
      final events = EventsStore(api, id);
      final values = <String, dynamic>{
        'child': child['id'],
        'title': 'Synthetic weekly event',
        'start': now.add(const Duration(minutes: 45)).toUtc().toIso8601String(),
        'end': now.add(const Duration(hours: 2)).toUtc().toIso8601String(),
        'location': '',
        'notes': '',
        'cancelled': false,
      };
      await events.save(values);
      await events.loadWeek(now);
      final entry = events.entries.firstWhere(
        (e) => e.title == 'Synthetic weekly event',
      );
      expect(events.canAdd, true);
      final alerts = TodayAlertsStore(api, id, clock: () => now);
      addTearDown(alerts.dispose);
      await alerts.refresh();
      expect(alerts.error, isNull);
      expect(
        alerts.events.any(
          (e) => e.id == entry.id && eventNeedsAttention(e, now),
        ),
        true,
      );
      await events.save({...values, 'cancelled': true}, id: entry.id);
      await alerts.refresh();
      expect(alerts.error, isNull);
      expect(alerts.events.any((e) => e.id == entry.id), false);
      final category = await api.request(
        'custom-activities/catalog/categories/',
        json: {'name': 'Synthetic games'},
      );
      final activities = ActivityStore(
        api,
        id,
        storage: NavigationMemoryStorage(),
      );
      addTearDown(activities.dispose);
      await activities.create('custom-activities/definitions/', {
        'name': 'Synthetic reading',
        'category_id': category['id'],
        'area_ids': [],
      });
      expect(activities.error, isNull);
      final definition = activities.definitions.firstWhere(
        (d) => d['name'] == 'Synthetic reading',
      );
      final running = await activities.start(definition);
      expect(running!['child_id'], child['id']);
      expect(activities.running.any((r) => r['id'] == running['id']), true);
      await activities.finish(
        running['id'] as int,
        await activities.finishDraft(running),
      );
      expect(activities.running.any((r) => r['id'] == running['id']), false);
    },
    skip: address.isEmpty ? 'Requires isolated Docker backend' : false,
  );
}
