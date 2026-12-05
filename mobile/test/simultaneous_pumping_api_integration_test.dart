import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'api_integration_test.dart' show MemoryStorage;

void main() {
  const address = String.fromEnvironment('API_TEST_URL');
  test(
    'real session saves both sides, reads and edits the same expression without adding intake',
    () async {
      final api = BabyBuddyApi(address);
      addTearDown(api.close);
      await api.login('mobile-test', 'mobile-test-only');
      final store = ApiCareStore(api, storage: MemoryStorage());
      addTearDown(store.dispose);
      await store.initialize();
      final child = store.childNames.entries
          .firstWhere((e) => e.value == 'Test Child')
          .key;
      await store.selectChild(child);
      expect((await store.feedingOptions()).simultaneousPumping, isTrue);
      for (final method in [
        FeedingMethod.left,
        FeedingMethod.right,
        FeedingMethod.both,
      ]) {
        final side = method == FeedingMethod.left ? 'right' : 'left';
        await store.start(CareKind.feeding);
        store.draft(CareKind.feeding)
          ..food = Food.breastMilk
          ..method = method
          ..simultaneousPumping = true
          ..pumpingSide = side
          ..pumpingMethod = method == FeedingMethod.left ? 'passive' : 'active'
          ..pumpingAmountMl = '30,5';
        await store.save(CareKind.feeding);
        expect(store.startedAt(CareKind.feeding), isNull);
        final list = await api.request(
          'workspace/resources/feedings/?child_id=$child',
        );
        final id = list['rows'][0]['id'];
        final form = await api.request('workspace/resources/feedings/$id/');
        final values = <String, dynamic>{
          for (final f in form['fields'] as List)
            if (f['disabled'] != true && f['type'] != 'file')
              f['name'] as String: f['value'],
        };
        expect(values['simultaneous_pumping'], true);
        expect(values['pumping_side'], side);
        expect(double.parse(values['pumping_amount_ml'] as String), 30.5);
        expect(values['amount'], '');
        values['pumping_amount_ml'] = '45';
        await api.request(
          'workspace/resources/feedings/$id/',
          form: {'values': jsonEncode(values)},
        );
        final updated = await api.request('workspace/resources/feedings/$id/');
        final fields = {
          for (final f in updated['fields'] as List) f['name']: f['value'],
        };
        expect(double.parse(fields['pumping_amount_ml'] as String), 45);
      }
      final pumping = await api.request(
        'workspace/resources/pumping/?child_id=$child',
      );
      expect(pumping['count'], 3);
      final history = await api.request(
        'workspace/history/?child_id=$child&kind=pumping',
      );
      for (final row in history['records'] as List) {
        expect(row['duration_seconds'], 0);
        expect('${row['details']}', contains('45'));
      }
    },
    skip: address.isEmpty,
  );
}
