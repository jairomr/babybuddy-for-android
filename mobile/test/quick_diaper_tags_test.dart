import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/care/quick_diaper_tags.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/test_care_store.dart';
import 'support/bath_fakes.dart';
import 'support/reminder_channel.dart';
import 'diaper_cream_test.dart' show DiaperApi;

class TagStore extends TestCareStore {
  List<Map> choices = [
    for (var i = 0; i < 7; i++) {'name': 'Tag $i', 'usage_count': i},
    {'name': 'Irritação', 'usage_count': 1},
  ];
  bool locked = false;
  @override
  bool get busy => locked;
  Object? failure;
  Completer<List<Map>>? pending;
  @override
  Future<List<Map>> diaperTags() async {
    if (failure != null) throw failure!;
    return pending == null ? choices : pending!.future;
  }
}

class TagApi extends DiaperApi {
  bool tagsSupported = true, disabled = false;
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    final response = await super.request(path, json: json, form: form);
    if (path.startsWith('workspace/forms/changes/') && tagsSupported) {
      response['fields'] = <Map>[
        ...(response['fields'] as List).cast<Map>(),
        {
          'name': 'tags',
          'type': 'tags',
          'value': '',
          'disabled': disabled,
          'suggestions': [
            {'name': 'Wet', 'usage_count': 9},
          ],
        },
      ];
    }
    return response;
  }
}

void main() {
  mockReminderChannel();
  Future<void> show(WidgetTester tester, TagStore store) => tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: QuickDiaperTags(
          key: ObjectKey(store.draft(CareKind.diaper)),
          store: store,
        ),
      ),
    ),
  );
  testWidgets(
    'five frequent tags, accent insensitive full search and removal',
    (tester) async {
      final store = TagStore();
      addTearDown(store.dispose);
      await show(tester, store);
      await tester.pumpAndSettle();
      expect(find.byType(FilterChip), findsNWidgets(5));
      expect(
        tester
            .widgetList<FilterChip>(find.byType(FilterChip))
            .map((c) => (c.label as Text).data),
        ['Tag 6', 'Tag 5', 'Tag 4', 'Tag 3', 'Tag 2'],
      );
      await tester.tap(find.text('Tag 6'));
      await tester.pump();
      expect(store.draft(CareKind.diaper).tags, '"Tag 6"');
      await tester.tap(find.byType(FilterChip).first);
      await tester.pump();
      expect(store.draft(CareKind.diaper).tags, isEmpty);
      await tester.enterText(find.byType(TextField), ' IRRITACAO ');
      await tester.pump();
      await tester.tap(find.text('Irritação'));
      await tester.pump();
      expect(store.draft(CareKind.diaper).tags, 'Irritação');
      tester.widget<InputChip>(find.byType(InputChip)).onDeleted!();
      await tester.pump();
      expect(store.draft(CareKind.diaper).tags, isEmpty);
      await tester.enterText(find.byType(TextField), 'missing');
      await tester.pump();
      expect(find.text('No matching tags'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '');
      store.locked = true;
      await show(tester, store);
      await tester.pump();
      expect(
        tester.widget<FilterChip>(find.byType(FilterChip).first).onSelected,
        isNull,
      );
    },
  );
  testWidgets('loading, failure, retry, empty catalog and selected draft', (
    tester,
  ) async {
    final store = TagStore()..failure = const ApiException(403);
    addTearDown(store.dispose);
    store.draft(CareKind.diaper).tags = 'Existing';
    await show(tester, store);
    await tester.pumpAndSettle();
    expect(find.text('Existing'), findsOneWidget);
    store.failure = null;
    store.pending = Completer<List<Map>>();
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    store.pending!.complete([]);
    await tester.pumpAndSettle();
    expect(find.text('No matching tags'), findsOneWidget);
    store.locked = true;
    await show(tester, store);
    await tester.pump();
    expect(tester.widget<InputChip>(find.byType(InputChip)).onDeleted, isNull);
  });
  test(
    'API catalog, draft restoration, failed save and successful payload',
    () async {
      final api = TagApi();
      addTearDown(api.close);
      final storage = BathMemoryStorage();
      final store = ApiCareStore(api, storage: storage);
      addTearDown(store.dispose);
      await store.initialize();
      expect((await store.diaperTags()).single['usage_count'], 9);
      store.draft(CareKind.diaper)
        ..tags = 'Wet, "Two words"'
        ..wet = true;
      await store.persistDrafts();
      final restored = ApiCareStore(api, storage: storage);
      addTearDown(restored.dispose);
      await restored.initialize();
      expect(restored.draft(CareKind.diaper).tags, 'Wet, "Two words"');
      api.writeFailure = const ApiException(422);
      await expectLater(
        store.save(CareKind.diaper),
        throwsA(isA<ApiException>()),
      );
      expect(store.draft(CareKind.diaper).tags, 'Wet, "Two words"');
      api.writeFailure = null;
      await store.save(CareKind.diaper);
      expect(api.writes.last['tags'], 'Wet, "Two words"');
      expect(store.draft(CareKind.diaper).tags, isEmpty);
      api.disabled = true;
      expect(await store.diaperTags(), isEmpty);
      api.tagsSupported = false;
      expect(await store.diaperTags(), isEmpty);
      store.draft(CareKind.diaper).tags = 'Wet';
      await expectLater(
        store.save(CareKind.diaper),
        throwsA(isA<ApiException>()),
      );
      expect(store.draft(CareKind.diaper).tags, 'Wet');
    },
  );
}
