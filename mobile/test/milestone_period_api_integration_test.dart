import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/milestones/milestone_store.dart';

void main() {
  const address = String.fromEnvironment('API_TEST_URL');
  test(
    'isolated API: old pending accumulates and late achievement belongs to actual month',
    () async {
      final api = BabyBuddyApi(address);
      addTearDown(api.close);
      await api.login('mobile-test', 'mobile-test-only');
      final dashboard = await api.request('dashboard/');
      final child = (dashboard['children'] as List).firstWhere(
        (c) => c['name'] == 'Test Child',
      )['id'];
      final codes = <String>[];
      for (final name in [
        'Period pending fixture',
        'Period achieved fixture',
      ]) {
        final created = await api.request(
          'milestones/definitions/',
          json: {
            'name': name,
            'description': 'Synthetic Android contract',
            'minimum_months': '0',
            'maximum_months': '1',
            'source_name': 'Fixture',
            'source_url': '',
          },
        );
        codes.add(created['code'] as String);
      }
      final today = DateTime(2026, 11, 30, 12);
      final previous = DateTime(today.year, today.month, 0);
      await api.request(
        'milestones/observation/',
        json: {
          'child_id': child,
          'code': codes[1],
          'day': milestoneDate(previous),
          'achieved': true,
        },
      );
      final store = MilestoneStore(api, '$child', clock: () => today)
        ..periodView = true;
      addTearDown(store.dispose);
      await store.refresh();
      expect(store.error, isNull);
      expect(store.pendingItems.any((i) => i.code == codes[0]), isTrue);
      expect(store.achievedItems.any((i) => i.code == codes[1]), isFalse);
      await store.mark(
        store.pendingItems.firstWhere((i) => i.code == codes[0]),
        today,
      );
      expect(store.error, isNull);
      expect(store.pendingItems.any((i) => i.code == codes[0]), isFalse);
      expect(store.achievedItems.any((i) => i.code == codes[0]), isTrue);
      await store.changeMonth(-1);
      expect(store.error, isNull);
      expect(store.pendingItems.any((i) => i.code == codes[0]), isTrue);
      expect(store.achievedItems.any((i) => i.code == codes[1]), isTrue);
      expect(store.achievedItems.any((i) => i.code == codes[0]), isFalse);
    },
    skip: address.isEmpty,
  );
}
