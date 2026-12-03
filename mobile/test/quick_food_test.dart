import 'support/test_care_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/app.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_editor.dart';
import 'package:babybuddy_mobile/features/feeding/feeding_options.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'support/bath_fakes.dart';
import 'support/reminder_channel.dart';
import 'feeding_catalog_test.dart' show FeedingApi;

class QuickFoodApi extends FeedingApi {
  final timerRequests = <String>[];
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (form != null &&
        (path.contains('timers') || form.containsKey('timer_id'))) {
      timerRequests.add(path);
    }
    return super.request(path, json: json, form: form);
  }
}

void main() {
  mockReminderChannel();
  test(
    'quick food persists separately, rejects safely and never consumes active timer',
    () async {
      final api = QuickFoodApi();
      addTearDown(api.close);
      final storage = BathMemoryStorage();
      final store = ApiCareStore(api, storage: storage);
      addTearDown(store.dispose);
      await store.initialize();
      final start = store.startedAt(CareKind.feeding);
      store.draft(CareKind.feeding)
        ..food = Food.breastMilk
        ..method = FeedingMethod.left
        ..notes = 'Breastfeeding draft';
      final food = store.foodDraft()
        ..method = FeedingMethod.parentFed
        ..notes = 'Food draft';
      food.portions.add(
        FoodPortion('Banana', amount: '20', unit: 'g', rating: 4),
      );
      await store.persistDrafts();
      final restored = ApiCareStore(api, storage: storage);
      addTearDown(restored.dispose);
      await restored.initialize();
      expect(restored.foodDraft().portions.single.name, 'Banana');
      expect(restored.draft(CareKind.feeding).notes, 'Breastfeeding draft');
      api.fail = true;
      await expectLater(store.saveFood(), throwsA(isA<ApiException>()));
      expect(store.foodDraft().notes, 'Food draft');
      expect(store.startedAt(CareKind.feeding), start);
      api.fail = false;
      await store.saveFood();
      expect(api.writes.single['start'], api.writes.single['end']);
      expect(api.writes.single['type'], 'solid food');
      expect(api.timerRequests, isEmpty);
      expect(store.startedAt(CareKind.feeding), start);
      expect(store.draft(CareKind.feeding).notes, 'Breastfeeding draft');
      expect(store.foodDraft().portions, isEmpty);
    },
  );
  testWidgets(
    'home Food opens directly, keeps cancelled draft and saves without timer',
    (tester) async {
      final store = TestCareStore();
      addTearDown(store.dispose);
      await tester.pumpWidget(
        BabyBuddyApp(store: store, initialLocale: const Locale('pt')),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('quick-food')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('quick-food')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('quick-food')));
      await tester.pumpAndSettle();
      expect(find.byType(CareEditor), findsOneWidget);
      expect(store.foodDraft().food, Food.solidFood);
      expect(store.startedAt(CareKind.feeding), isNull);
      expect(find.text('Comida sólida'), findsNothing);
      expect(find.text('Leite materno'), findsNothing);
      await tester.tap(find.text('Com ajuda'));
      await tester.pumpAndSettle();
      final search = find.widgetWithText(
        TextField,
        'Buscar ou adicionar alimento',
      );
      await tester.ensureVisible(search);
      await tester.enterText(search, 'Banana');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Adicionar alimento'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Fechar'));
      await tester.pumpAndSettle();
      expect(store.foodDraft().portions.single.name, 'Banana');
      expect(store.entries, isEmpty);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('quick-food')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('quick-food')));
      await tester.pumpAndSettle();
      expect(find.text('Banana'), findsOneWidget);
      await tester.tap(find.byKey(const Key('save-care')));
      await tester.pumpAndSettle();
      expect(store.entries.single.food, Food.solidFood);
      expect(store.entries.single.startedAt, isNull);
      expect(store.startedAt(CareKind.feeding), isNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  test(
    'demo quick food never clears an active feeding or another child draft',
    () async {
      final store = TestCareStore();
      addTearDown(store.dispose);
      store.start(CareKind.feeding);
      final start = store.startedAt(CareKind.feeding);
      store.draft(CareKind.feeding).notes = 'Milk';
      store.foodDraft()
        ..method = FeedingMethod.selfFed
        ..notes = 'Food';
      await store.selectChild('leo');
      expect(store.foodDraft().notes, isEmpty);
      await store.selectChild('bia');
      await store.saveFood();
      expect(store.startedAt(CareKind.feeding), start);
      expect(store.draft(CareKind.feeding).notes, 'Milk');
    },
  );
}
