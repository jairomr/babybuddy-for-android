import 'support/test_care_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/care/care_editor.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/feeding/feeding_options.dart';
import 'package:babybuddy_mobile/features/feeding/food_portions_editor.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';

class CatalogStore extends TestCareStore {
  @override
  Future<FeedingOptions> feedingOptions() async => const FeedingOptions(
    supported: true,
    units: {'ml': 'mL', 'l': 'L', 'g': 'g', 'kg': 'kg'},
    defaultUnit: 'ml',
    foods: ['Maçã', 'Feijão'],
    quickFoods: ['Feijão'],
  );
}

void main() {
  testWidgets(
    'search, favorites, quantities and clearing rating preserve draft on close',
    (tester) async {
      final store = CatalogStore();
      addTearDown(store.dispose);
      store.start(CareKind.feeding);
      final draft = store.draft(CareKind.feeding)
        ..food = Food.solidFood
        ..method = FeedingMethod.selfFed;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) =>
                      CareEditor(store: store, kind: CareKind.feeding),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Feijão'));
      await tester.tap(find.text('Feijão'));
      await tester.pumpAndSettle();
      expect(draft.portions.single.name, 'Feijão');
      final search = find.widgetWithText(TextField, 'Search or add food');
      await tester.ensureVisible(search);
      await tester.enterText(search, 'maca');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Maçã'));
      await tester.tap(find.text('Maçã'));
      await tester.pumpAndSettle();
      expect(draft.portions.length, 2);
      final rating = find.text('5').first;
      await tester.ensureVisible(rating);
      await tester.tap(rating);
      await tester.pumpAndSettle();
      expect(draft.portions.first.rating, 5);
      await tester.tap(rating);
      await tester.pumpAndSettle();
      expect(draft.portions.first.rating, isNull);
      final amount = find
          .descendant(
            of: find.byType(FoodPortionsEditor),
            matching: find.byType(TextFormField),
          )
          .first;
      await tester.ensureVisible(amount);
      await tester.enterText(amount, '30,5');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(draft.portions.first.amount, '30,5');
      expect(store.startedAt(CareKind.feeding), isNotNull);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Feijão'), findsOneWidget);
      expect(draft.portions.length, 2);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
