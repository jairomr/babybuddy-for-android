import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/feeding/feeding_options.dart';
import 'api_integration_test.dart' show MemoryStorage;

void main() {
  const address = String.fromEnvironment('API_TEST_URL');
  test(
    'isolated Django saves foods atomically, converts units, ranks per child and exposes history',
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
      expect((await store.feedingOptions()).supported, isTrue);
      await store.start(CareKind.feeding);
      final draft = store.draft(CareKind.feeding)
        ..food = Food.solidFood
        ..method = FeedingMethod.selfFed
        ..amount = '0,1'
        ..amountUnit = 'kg'
        ..notes = 'food catalog Android fixture';
      draft.portions.addAll([
        FoodPortion('Maçã fixture', amount: '0.03', unit: 'kg', rating: 5),
        FoodPortion('Água fixture', amount: '50', unit: 'ml', rating: 3),
      ]);
      await store.save(CareKind.feeding);
      expect(store.startedAt(CareKind.feeding), isNull);
      final list = await api.request(
        'workspace/resources/feedings/?child_id=$child',
      );
      final id = list['rows'][0]['id'];
      final form = await api.request('workspace/resources/feedings/$id/');
      final fields = {
        for (final f in form['fields'] as List) f['name']: f['value'],
      };
      final portions = jsonDecode(fields['food_entries'] as String) as List;
      expect(portions[0]['amount'], 30);
      expect(portions[0]['unit'], 'g');
      expect(portions[0]['rating'], 5);
      expect(portions[1]['amount'], 50);
      expect(portions[1]['unit'], 'ml');
      expect(fields['amount'], anyOf('', null));
      final options = await store.feedingOptions();
      expect(options.quickFoods, contains('Maçã fixture'));
      expect(store.entries.first.details.join(' '), contains('Maçã fixture'));
      final other = store.childNames.entries
          .firstWhere((e) => e.value == 'Other Child')
          .key;
      await store.selectChild(other);
      expect((await store.feedingOptions()).quickFoods, isEmpty);
      await store.selectChild(child);
      await store.start(CareKind.feeding);
      store.draft(CareKind.feeding)
        ..food = Food.formula
        ..method = FeedingMethod.bottle
        ..amount = '125'
        ..amountUnit = 'ml';
      await store.save(CareKind.feeding);
      final formulaList = await api.request(
        'workspace/resources/feedings/?child_id=$child',
      );
      final detail = await api.request(
        'workspace/resources/feedings/${formulaList['rows'][0]['id']}/',
      );
      final values = {
        for (final f in detail['fields'] as List) f['name']: f['value'],
      };
      expect(double.parse('${values['amount']}'), 125);
      expect(values['amount_unit'], 'ml');
      // Quick food has no timer, even with a separate feeding in progress.
      await store.start(CareKind.feeding);
      final activeStart = store.startedAt(CareKind.feeding);
      store.draft(CareKind.feeding).notes = 'Keep breastfeeding draft';
      store.foodDraft()
        ..method = FeedingMethod.parentFed
        ..notes = 'quick food fixture';
      store.foodDraft().portions.add(
        FoodPortion('Banana fixture', amount: '20', unit: 'g', rating: 4),
      );
      await store.saveFood();
      expect(store.startedAt(CareKind.feeding), activeStart);
      expect(store.draft(CareKind.feeding).notes, 'Keep breastfeeding draft');
      final quickList = await api.request(
        'workspace/resources/feedings/?child_id=$child',
      );
      final quickDetail = await api.request(
        'workspace/resources/feedings/${quickList['rows'][0]['id']}/',
      );
      final quickValues = {
        for (final f in quickDetail['fields'] as List) f['name']: f['value'],
      };
      expect(quickValues['start'], quickValues['end']);
      expect(quickValues['type'], 'solid food');
      expect(quickValues['notes'], 'quick food fixture');
    },
    skip: address.isEmpty,
  );
}
