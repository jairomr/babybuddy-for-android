import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/baths/bath_store.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'support/bath_fakes.dart';

void main() {
  const address = String.fromEnvironment('BATH_API_URL');
  test(
    'isolated Django: bath and cream survive actual HTTP round trips',
    () async {
      final api = BabyBuddyApi(address);
      addTearDown(api.close);
      await api.login('mobile-test', 'mobile-test-only');
      final care = ApiCareStore(api, storage: BathMemoryStorage());
      addTearDown(care.dispose);
      await care.initialize();
      final bath = BathStore(api, care.childId, storage: BathMemoryStorage());
      addTearDown(bath.dispose);
      await bath.initialize();
      expect(bath.canAdd, isTrue);
      bath.update(
        text: 'Synthetic bath',
        time: DateTime.now().subtract(const Duration(minutes: 5)),
      );
      expect(await bath.save(), isTrue, reason: '${bath.error}');
      expect(bath.rows.first['notes'], 'Synthetic bath');
      final latest = bath.latestAt;
      bath.update(time: DateTime.now().subtract(const Duration(days: 1)));
      expect(await bath.save(), isTrue);
      expect(bath.latestAt, latest);
      for (final value in [true, false]) {
        care.setDiaper(wet: true, rashCream: value);
        await care.save(CareKind.diaper);
        final history = await api.request(
          'workspace/history/?child_id=${care.childId}&kind=changes',
        );
        final id = (history['records'] as List).first['id']
            .toString()
            .split(':')
            .last;
        final entry = await api.request('workspace/resources/changes/$id/');
        expect(
          (entry['fields'] as List).firstWhere(
            (f) => f['name'] == 'rash_cream',
          )['value'],
          value.toString(),
        );
      }
    },
    skip: address.isEmpty
        ? 'Requires isolated bath backend in Docker/Jatoba'
        : false,
  );
}
