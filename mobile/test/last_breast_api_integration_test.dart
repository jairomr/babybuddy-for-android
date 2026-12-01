import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'api_integration_test.dart' show MemoryStorage;

void main() {
  const address = String.fromEnvironment('API_TEST_URL');
  test('isolated API stores both breasts and last breast', () async {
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
    await store.start(CareKind.feeding);
    store.draft(CareKind.feeding)
      ..food = Food.breastMilk
      ..method = FeedingMethod.both
      ..lastBreast = 'left'
      ..notes = 'Both breasts Android fixture';
    await store.save(CareKind.feeding);
    final list = await api.request(
      'workspace/resources/feedings/?child_id=$child',
    );
    final entry = await api.request(
      'workspace/resources/feedings/${list['rows'][0]['id']}/',
    );
    final fields = {
      for (final f in entry['fields'] as List) f['name']: f['value'],
    };
    expect(fields['method'], 'both breasts');
    expect(fields['last_breast'], 'left');
    expect(store.startedAt(CareKind.feeding), isNull);
  }, skip: address.isEmpty);
}
