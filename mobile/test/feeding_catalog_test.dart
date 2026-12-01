import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/feeding/feeding_options.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'support/bath_fakes.dart';
import 'support/reminder_channel.dart';
import 'diaper_cream_test.dart' show DiaperApi;

class FeedingApi extends DiaperApi {
  bool catalog = true, fail = false;
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path.startsWith('workspace/forms/feedings/')) {
      return {
        'fields': [
          for (final name in [
            'child',
            'start',
            'end',
            'type',
            'method',
            'amount',
            'notes',
          ])
            {'name': name, 'type': 'text', 'value': ''},
          {
            'name': 'amount_unit',
            'value': 'ml',
            'options': [
              {'value': 'ml', 'label': 'mL'},
              {'value': 'g', 'label': 'g'},
            ],
          },
          if (catalog)
            {
              'name': 'food_entries',
              'value': '[]',
              'suggestions': [
                {'name': 'Maçã'},
              ],
              'quick_options': ['Maçã'],
            },
        ],
      };
    }
    if (path.contains('/status/')) {
      return {
        'active': true,
        'can_convert': true,
        'start_at': bathNow.toIso8601String(),
      };
    }
    if (path.startsWith('workspace/resources/timers/') && form == null) {
      return {
        'rows': [
          {'id': 1, 'name': 'feedings', 'active': true},
        ],
        'count': 1,
        'page_size': 20,
      };
    }
    if (path == 'workspace/resources/feedings/' && form != null) {
      if (fail) throw const ApiException(422);
      writes.add(jsonDecode(form['values']!) as Map<String, dynamic>);
      return {'id': 2};
    }
    return super.request(path, json: json, form: form);
  }
}

void main() {
  mockReminderChannel();
  test(
    'search folds accents and whitespace; metadata retains server ranking and units',
    () {
      expect(foodSearchKey('  MAÇÃ  '), 'maca');
      expect(foodSearchKey('Feija\u0303o'), 'feijao');
      expect(
        FoodPortion('Arroz', amount: '12,5', rating: 4).toJson()['amount'],
        '12.5',
      );
    },
  );
  test(
    'portions and unit survive restart, child switch and rejection; one atomic feeding write',
    () async {
      final api = FeedingApi();
      final storage = BathMemoryStorage();
      addTearDown(api.close);
      final store = ApiCareStore(api, storage: storage);
      addTearDown(store.dispose);
      await store.initialize();
      final options = await store.feedingOptions();
      expect(options.quickFoods, ['Maçã']);
      expect(options.defaultUnit, 'ml');
      final draft = store.draft(CareKind.feeding)
        ..food = Food.solidFood
        ..method = FeedingMethod.parentFed
        ..amountUnit = 'g';
      draft.portions.add(
        FoodPortion('Maçã', amount: '12,5', unit: 'g', rating: 5),
      );
      await store.persistDrafts();
      final restored = ApiCareStore(api, storage: storage);
      addTearDown(restored.dispose);
      await restored.initialize();
      expect(restored.draft(CareKind.feeding).portions.single.rating, 5);
      expect(restored.draft(CareKind.feeding).amountUnit, 'g');
      api.fail = true;
      await expectLater(
        store.save(CareKind.feeding),
        throwsA(isA<ApiException>()),
      );
      expect(draft.portions.single.name, 'Maçã');
      expect(store.startedAt(CareKind.feeding), isNotNull);
      api.fail = false;
      await store.save(CareKind.feeding);
      expect(api.writes.length, 1);
      expect(jsonDecode(api.writes.single['food_entries'] as String), [
        {'name': 'Maçã', 'amount': '12.5', 'unit': 'g', 'rating': 5},
      ]);
      expect(store.draft(CareKind.feeding).portions, isEmpty);
    },
  );
  test(
    'unsupported catalog and incompatible methods refuse without writes',
    () async {
      final api = FeedingApi();
      addTearDown(api.close);
      final store = ApiCareStore(api, storage: BathMemoryStorage());
      addTearDown(store.dispose);
      await store.initialize();
      final draft = store.draft(CareKind.feeding)
        ..food = Food.solidFood
        ..method = FeedingMethod.bottle;
      await expectLater(
        store.save(CareKind.feeding),
        throwsA(isA<ApiException>()),
      );
      draft.method = FeedingMethod.selfFed;
      draft.portions.add(FoodPortion('Rice'));
      api.catalog = false;
      await expectLater(
        store.save(CareKind.feeding),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 501)),
      );
      expect(api.writes, isEmpty);
    },
  );
}
