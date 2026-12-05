import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/care/care_editor.dart';
import 'package:babybuddy_mobile/features/care/journal_field_rules.dart';
import 'package:babybuddy_mobile/features/feeding/feeding_options.dart';
import 'package:babybuddy_mobile/features/feeding/simultaneous_pumping_fields.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'feeding_catalog_test.dart' show FeedingApi;
import 'support/bath_fakes.dart';
import 'support/reminder_channel.dart';
import 'support/test_care_store.dart';

class ExpressionApi extends FeedingApi {
  bool expression = true, permitted = true;
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    final result = await super.request(path, json: json, form: form);
    if (path.startsWith('workspace/forms/feedings/') && expression) {
      for (final name in [
        'simultaneous_pumping',
        'pumping_side',
        'pumping_method',
        'pumping_amount_ml',
      ]) {
        (result['fields'] as List).add({
          'name': name,
          'value': '',
          'disabled': !permitted,
        });
      }
    }
    return result;
  }
}

class ExpressionStore extends TestCareStore {
  bool permitted = true;
  @override
  Future<FeedingOptions> feedingOptions() async =>
      FeedingOptions(supported: true, simultaneousPumping: permitted);
}

void main() {
  mockReminderChannel();
  testWidgets(
    'expression validates side, method and finite positive amount in both themes',
    (tester) async {
      final draft = CareDraft()
        ..food = Food.breastMilk
        ..method = FeedingMethod.right
        ..simultaneousPumping = true;
      final key = GlobalKey<FormState>();
      bool available = true;
      Future<void> mount(Brightness brightness) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(brightness: brightness),
            locale: const Locale('pt', 'BR'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: StatefulBuilder(
                  builder: (context, setState) => Form(
                    key: key,
                    child: SimultaneousPumpingFields(
                      draft: draft,
                      available: available,
                      onChanged: () => setState(() {}),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await mount(Brightness.light);
      expect(key.currentState!.validate(), isFalse);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pumping-side-right')));
      await tester.tap(find.byKey(const Key('pumping-method-active')));
      await tester.enterText(find.byKey(const Key('pumping-amount-ml')), '45');
      expect(key.currentState!.validate(), isFalse);
      await tester.tap(find.byKey(const Key('pumping-side-left')));
      for (final value in ['NaN', '-1', '0', '']) {
        await tester.enterText(
          find.byKey(const Key('pumping-amount-ml')),
          value,
        );
        expect(key.currentState!.validate(), isFalse);
      }
      await tester.enterText(
        find.byKey(const Key('pumping-amount-ml')),
        '45,5',
      );
      expect(key.currentState!.validate(), isTrue);
      draft.method = FeedingMethod.both;
      await mount(Brightness.dark);
      await tester.tap(find.byKey(const Key('pumping-side-right')));
      expect(key.currentState!.validate(), isTrue);
      available = false;
      await mount(Brightness.dark);
      expect(find.byKey(const Key('pumping-amount-ml')), findsNothing);
      await tester.tap(find.byKey(const Key('simultaneous-pumping')));
      await tester.pumpAndSettle();
      expect(draft.simultaneousPumping, isFalse);
      expect(
        tester
            .widget<SwitchListTile>(
              find.byKey(const Key('simultaneous-pumping')),
            )
            .onChanged,
        isNull,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );
  test(
    'expression draft survives restart and failure; one feeding request saves both',
    () async {
      final api = ExpressionApi();
      addTearDown(api.close);
      final storage = BathMemoryStorage();
      final store = ApiCareStore(api, storage: storage);
      addTearDown(store.dispose);
      await store.initialize();
      store.draft(CareKind.feeding)
        ..food = Food.breastMilk
        ..method = FeedingMethod.left
        ..simultaneousPumping = true
        ..pumpingSide = 'right'
        ..pumpingMethod = 'passive'
        ..pumpingAmountMl = '30,5';
      await store.persistDrafts();
      final restored = ApiCareStore(api, storage: storage);
      addTearDown(restored.dispose);
      await restored.initialize();
      final draft = restored.draft(CareKind.feeding);
      expect(draft.simultaneousPumping, isTrue);
      expect(draft.pumpingSide, 'right');
      expect(draft.pumpingMethod, 'passive');
      expect(draft.pumpingAmountMl, '30,5');
      api.fail = true;
      await expectLater(
        restored.save(CareKind.feeding),
        throwsA(isA<ApiException>()),
      );
      expect(draft.pumpingAmountMl, '30,5');
      expect(api.writes, isEmpty);
      api.fail = false;
      await restored.save(CareKind.feeding);
      expect(api.writes, hasLength(1));
      expect(api.writes.single['amount'], '');
      expect(api.writes.single['pumping_amount_ml'], 30.5);
      expect(api.writes.single['pumping_method'], 'passive');
      expect(api.writes.single['pumping_side'], 'right');
      expect(restored.draft(CareKind.feeding).simultaneousPumping, isFalse);
    },
  );

  test(
    'unsupported or forbidden server retains explicit draft without writing',
    () async {
      final api = ExpressionApi();
      addTearDown(api.close);
      final store = ApiCareStore(api, storage: BathMemoryStorage());
      addTearDown(store.dispose);
      await store.initialize();
      final draft = store.draft(CareKind.feeding)
        ..food = Food.breastMilk
        ..method = FeedingMethod.right
        ..simultaneousPumping = true
        ..pumpingSide = 'left'
        ..pumpingMethod = 'active'
        ..pumpingAmountMl = '45';
      for (final available in [false, true]) {
        api.expression = available;
        api.permitted = !available;
        expect((await store.feedingOptions()).simultaneousPumping, isFalse);
        await expectLater(
          store.save(CareKind.feeding),
          throwsA(isA<ApiException>().having((e) => e.status, 'status', 501)),
        );
        expect(draft.pumpingAmountMl, '45');
        expect(api.writes, isEmpty);
      }
    },
  );

  test(
    'invalid expression is rejected; other food never receives stale expression',
    () async {
      final api = ExpressionApi();
      addTearDown(api.close);
      final store = ApiCareStore(api, storage: BathMemoryStorage());
      addTearDown(store.dispose);
      await store.initialize();
      final draft = store.draft(CareKind.feeding)
        ..food = Food.breastMilk
        ..method = FeedingMethod.right
        ..simultaneousPumping = true
        ..pumpingSide = 'left'
        ..pumpingMethod = 'active'
        ..pumpingAmountMl = '0';
      await expectLater(
        store.save(CareKind.feeding),
        throwsA(isA<ApiException>()),
      );
      draft.pumpingAmountMl = '45';
      draft.pumpingSide = 'right';
      await expectLater(
        store.save(CareKind.feeding),
        throwsA(isA<ApiException>()),
      );
      draft.pumpingSide = 'left';
      draft.pumpingMethod = '';
      await expectLater(
        store.save(CareKind.feeding),
        throwsA(isA<ApiException>()),
      );
      expect(api.writes, isEmpty);
      draft.food = Food.formula;
      draft.method = FeedingMethod.bottle;
      await store.save(CareKind.feeding);
      expect(api.writes.single['simultaneous_pumping'], false);
      expect(api.writes.single['pumping_amount_ml'], '');
    },
  );

  test(
    'journal shows conditional expression fields and normalizes hidden values',
    () {
      final values = <String, dynamic>{
        'type': 'breast milk',
        'method': 'left breast',
        'simultaneous_pumping': true,
        'pumping_side': 'right',
        'pumping_method': 'passive',
        'pumping_amount_ml': '30',
      };
      expect(journalFieldVisible('simultaneous_pumping', values), isTrue);
      expect(journalFieldVisible('pumping_amount_ml', values), isTrue);
      values['simultaneous_pumping'] = false;
      expect(journalFieldVisible('pumping_side', values), isFalse);
      values['type'] = 'formula';
      values['method'] = 'bottle';
      normalizeJournalValues(values);
      expect(values['pumping_side'], '');
      expect(values['pumping_method'], '');
      expect(values['pumping_amount_ml'], '');
      expect(journalFieldVisible('simultaneous_pumping', values), isFalse);
    },
  );

  testWidgets(
    'normal feeding editor retains expression after closing and keeps choices optional',
    (tester) async {
      final store = ExpressionStore();
      addTearDown(store.dispose);
      store.start(CareKind.feeding);
      store.draft(CareKind.feeding)
        ..food = Food.breastMilk
        ..method = FeedingMethod.left;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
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
      expect(find.byKey(const Key('pumping-amount-ml')), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('simultaneous-pumping')));
      await tester.tap(find.byKey(const Key('simultaneous-pumping')));
      await tester.pumpAndSettle();
      expect(store.draft(CareKind.feeding).pumpingSide, 'right');
      await tester.ensureVisible(
        find.byKey(const Key('pumping-method-passive')),
      );
      await tester.tap(find.byKey(const Key('pumping-method-passive')));
      await tester.enterText(
        find.byKey(const Key('pumping-amount-ml')),
        '30,5',
      );
      await tester.tap(find.byTooltip('Fechar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(store.draft(CareKind.feeding).pumpingAmountMl, '30,5');
      expect(
        tester
            .widget<ChoiceChip>(find.byKey(const Key('pumping-method-passive')))
            .selected,
        isTrue,
      );
      await tester.ensureVisible(find.byKey(const Key('simultaneous-pumping')));
      await tester.tap(find.byKey(const Key('simultaneous-pumping')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pumping-amount-ml')), findsNothing);
      expect(store.draft(CareKind.feeding).pumpingAmountMl, '30,5');
      await tester.pumpWidget(const SizedBox());
    },
  );
}
