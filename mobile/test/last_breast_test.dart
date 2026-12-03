import 'support/test_care_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_editor.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/bath_fakes.dart';
import 'support/reminder_channel.dart';
import 'feeding_catalog_test.dart' show FeedingApi;

class LastBreastApi extends FeedingApi {
  bool supportsLastBreast = true;
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    final result = await super.request(path, json: json, form: form);
    if (path.startsWith('workspace/forms/feedings/') && supportsLastBreast) {
      (result['fields'] as List).add({
        'name': 'last_breast',
        'value': '',
        'type': 'select',
      });
    }
    return result;
  }
}

void main() {
  mockReminderChannel();
  test(
    'last breast persists, survives failure and sends only for both',
    () async {
      final api = LastBreastApi();
      addTearDown(api.close);
      final storage = BathMemoryStorage();
      final store = ApiCareStore(api, storage: storage);
      addTearDown(store.dispose);
      await store.initialize();
      store.draft(CareKind.feeding)
        ..food = Food.breastMilk
        ..method = FeedingMethod.both
        ..lastBreast = 'right';
      await store.persistDrafts();
      final restored = ApiCareStore(api, storage: storage);
      addTearDown(restored.dispose);
      await restored.initialize();
      expect(restored.draft(CareKind.feeding).lastBreast, 'right');
      api.fail = true;
      await expectLater(
        store.save(CareKind.feeding),
        throwsA(isA<ApiException>()),
      );
      expect(store.draft(CareKind.feeding).lastBreast, 'right');
      api.fail = false;
      await store.save(CareKind.feeding);
      expect(api.writes.last['last_breast'], 'right');
      expect(store.draft(CareKind.feeding).lastBreast, isNull);
      store.draft(CareKind.feeding)
        ..food = Food.breastMilk
        ..method = FeedingMethod.left
        ..lastBreast = 'right';
      await store.save(CareKind.feeding);
      expect(api.writes.last['last_breast'], '');
      store.draft(CareKind.feeding)
        ..food = Food.breastMilk
        ..method = FeedingMethod.both
        ..lastBreast = 'left';
      api.supportsLastBreast = false;
      await expectLater(
        store.save(CareKind.feeding),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 501)),
      );
      expect(api.writes.length, 2);
      expect(store.draft(CareKind.feeding).lastBreast, 'left');
    },
  );
  testWidgets(
    'both exposes left/right, toggles optional choice and retains after close',
    (tester) async {
      final store = TestCareStore();
      addTearDown(store.dispose);
      store.start(CareKind.feeding);
      store.draft(CareKind.feeding)
        ..food = Food.breastMilk
        ..method = FeedingMethod.both;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt'),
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
      final right = find.byKey(const Key('last-breast-right'));
      await tester.ensureVisible(right);
      await tester.tap(right);
      await tester.pumpAndSettle();
      expect(store.draft(CareKind.feeding).lastBreast, 'right');
      await tester.tap(right);
      await tester.pumpAndSettle();
      expect(store.draft(CareKind.feeding).lastBreast, isNull);
      await tester.tap(right);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Fechar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(right).selected, isTrue);
      await tester.ensureVisible(find.text('Esquerdo').first);
      await tester.tap(find.text('Esquerdo').first);
      await tester.pumpAndSettle();
      expect(right, findsNothing);
      await tester.tap(find.text('Ambos'));
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(right).selected, isTrue);
      await tester.tap(find.byKey(const Key('save-care')));
      await tester.pumpAndSettle();
      expect(store.entries.single.lastBreast, 'right');
      await tester.pumpWidget(const SizedBox());
    },
  );
}
