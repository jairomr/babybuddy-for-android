import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'support/bath_fakes.dart';

void main() {
  const address = String.fromEnvironment('API_TEST_URL');
  test(
    'real session exposes reference averages, saves rash and reloads history',
    () async {
      final api = BabyBuddyApi(address);
      addTearDown(api.close);
      await api.login('mobile-test', 'mobile-test-only');
      final store = ApiCareStore(api, storage: BathMemoryStorage());
      addTearDown(store.dispose);
      await store.initialize();
      final child = store.childNames.entries
          .firstWhere((e) => e.value == 'Test Child')
          .key;
      await store.selectChild(child);
      final path = 'children/$child/diaper-inventory/';
      final inventory = await api.request(path);
      final forecast = inventory['size_forecast'] as Map;
      expect(forecast['reference']['min_kg'], 4.25);
      expect(forecast['reference']['max_kg'], 7);
      expect(forecast['status'], 'estimated');
      expect(forecast['days_until_change'], 84);
      expect(forecast['horizon_days'], isNull);
      expect(
        DateTime.parse(
          forecast['change_on'] as String,
        ).difference(DateTime.parse(forecast['estimated_on'] as String)).inDays,
        84,
      );
      expect(forecast['next_size'], 'size_04');
      final weightReport = await api.request(
        'reports/weight/?child_id=$child&reference=off',
      );
      final metrics =
          (weightReport['insights'] as List).single['metrics'] as List;
      final estimated = metrics.singleWhere(
        (m) => m['label'] == 'Peso estimado',
      );
      expect(estimated['value'], '3,53 kg');
      expect(metrics.first['value'], '3,45 kg');
      store.setDiaper(wet: true, rashSeverity: 'severe');
      store.draft(CareKind.diaper).notes = 'rash size contract';
      await store.save(CareKind.diaper);
      expect(store.draft(CareKind.diaper).rashSeverity, '');
      final entry = store.entries.singleWhere(
        (e) => e.notes == 'rash size contract',
      );
      expect(entry.details.join(' '), contains('Assadura: Intensa'));
      expect(entry.pending, false);
      final after = await api.request(path);
      expect(after['current_size'], inventory['current_size']);
      expect(after['balance'], (inventory['balance'] as int) - 1);
    },
    skip: address.isEmpty,
  );
}
