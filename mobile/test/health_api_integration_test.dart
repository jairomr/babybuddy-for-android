import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/health/health_kind.dart';
import 'package:babybuddy_mobile/features/health/health_store.dart';
import 'support/bath_fakes.dart';

void main() {
  const address = String.fromEnvironment('HEALTH_API_URL');
  test(
    'isolated HTTP: all six resources, units, times, history and reports',
    () async {
      final api = BabyBuddyApi(address);
      addTearDown(api.close);
      await api.login('health-test', 'health-test-only');
      final dashboard = await api.request('dashboard/');
      final child = '${dashboard['children'][0]['id']}';
      final otherChild = '${dashboard['children'][1]['id']}';
      final now = DateTime.now().subtract(const Duration(minutes: 5));
      for (final kind in HealthKind.values) {
        final store = HealthRecordStore(
          api,
          child,
          kind,
          storage: BathMemoryStorage(),
          clock: () => now,
        );
        addTearDown(store.dispose);
        await store.initialize();
        expect(store.ready, isTrue, reason: '${kind.resource}: ${store.error}');
        if (kind == HealthKind.incident) {
          final option = store
              .options('situation')
              .firstWhere((o) => '${o['value']}'.isNotEmpty);
          store.update('situation', option['value']);
          expect(store.value('intensity'), '');
        } else {
          store.update(kind.field, switch (kind) {
            HealthKind.weight => '12,5',
            HealthKind.height => '62',
            HealthKind.head => '41',
            HealthKind.temperature => '36,6',
            _ => '16,2',
          });
        }
        store.update('notes', 'Synthetic ${kind.resource}');
        if (kind == HealthKind.weight) {
          expect(store.value('unit'), 'lb');
          store.update('measured_time', '10:30');
        }
        expect(
          await store.save(),
          isTrue,
          reason: '${kind.resource}: ${store.error}',
        );
        final list = await api.request(
          'workspace/resources/${kind.resource}/?child_id=$child',
        );
        final row = (list['rows'] as List).first;
        expect(row['notes'], 'Synthetic ${kind.resource}');
        final saved = await api.request(
          'workspace/resources/${kind.resource}/${row['id']}/',
        );
        final fields = {
          for (final f in saved['fields'] as List) '${f['name']}': f['value'],
        };
        expect('${fields['child']}', child);
        if (kind.hasTime) {
          // Server projects local form times; confirm canonical history instants separately.
          expect(
            DateTime.parse(row['at'] as String).difference(now).inSeconds.abs(),
            lessThan(2),
          );
        }
        if (kind == HealthKind.weight) {
          expect('${fields['unit']}', 'lb');
          expect(double.parse('${fields['weight']}'), closeTo(12.5, .01));
          expect('${fields['measured_time']}', startsWith('10:30'));
        }
        final history = HealthHistoryStore(api, child, kind);
        addTearDown(history.dispose);
        await history.reload();
        expect(history.error, isNull);
        expect(history.chartError, isNull);
        if (kind.isMetric) expect(history.figure!['data'], isNotEmpty);
        final other = await api.request(
          'workspace/resources/${kind.resource}/?child_id=$otherChild',
        );
        expect(other['count'], 0);
      }
      for (var i = 0; i < 2; i++) {
        final record = HealthRecordStore(
          api,
          child,
          HealthKind.incident,
          storage: BathMemoryStorage(),
        );
        addTearDown(record.dispose);
        await record.initialize();
        record.update(
          'situation',
          record
              .options('situation')
              .firstWhere((o) => '${o['value']}'.isNotEmpty)['value'],
        );
        if (i == 1) {
          record.update(
            'intensity',
            record
                .options('intensity')
                .firstWhere((o) => '${o['value']}'.isNotEmpty)['value'],
          );
        }
        expect(await record.save(), isTrue);
      }
      final history = HealthHistoryStore(api, child, HealthKind.incident);
      addTearDown(history.dispose);
      await history.reload();
      expect(history.total, 3);
      expect(history.rows.length, 2);
      await history.reload(2);
      expect(history.rows.length, 1);
      final journal = await api.request(
        'workspace/history/?child_id=$child&kind=incidents',
      );
      expect(journal['count'], 3);
      await api.logout();
    },
    skip: address.isEmpty
        ? 'Requires disposable health backend in Docker/Jatoba'
        : false,
  );
}
