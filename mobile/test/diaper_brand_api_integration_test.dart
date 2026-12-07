import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/more/more_store.dart';

void main() {
  const address = String.fromEnvironment('API_TEST_URL');
  test(
    'isolated profile round trip preserves brand values and restores defaults',
    () async {
      final api = BabyBuddyApi(address);
      addTearDown(api.close);
      await api.login('preview_parent', 'PreviewBrand!2026');
      final store = MoreStore(api, '2', 'workspace/resources/children/2/');
      addTearDown(store.dispose);
      await store.load();
      expect(store.error, isNull);
      expect(
        await store.saveProfile({
          'diaper_limit_mode': 'custom',
          'diaper_brand': 'Integration package',
          'diaper_size_03_max_kg': '8.5',
        }),
        isTrue,
      );
      await store.load();
      Map field(String name) =>
          (store.data!['fields'] as List).firstWhere((f) => f['name'] == name)
              as Map;
      expect(field('diaper_brand')['value'], 'Integration package');
      expect(field('diaper_size_03_max_kg')['value'], '8.5');
      expect(await store.saveProfile({'diaper_limit_mode': 'default'}), isTrue);
      await store.load();
      expect(field('diaper_brand')['value'], '');
      expect(field('diaper_size_03_max_kg')['value'], '7.0');
    },
    skip: address.isEmpty ? 'Requires isolated Docker backend' : false,
  );
}
