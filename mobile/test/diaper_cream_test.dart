import 'package:babybuddy_mobile/features/care/care_screen.dart';
import 'package:babybuddy_mobile/features/baths/bath_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/core/network/api_error_message.dart';
import 'package:babybuddy_mobile/core/platform_browser.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/bath_fakes.dart';
import 'support/reminder_channel.dart';

class DiaperApi extends BathFakeApi {
  bool creamSupported = true;
  bool rashSupported = true;
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (form != null) return super.request(path, form: form);
    if (path == 'workspace/' || path.contains('baths/')) {
      return super.request(path);
    }
    if (path == 'dashboard/') {
      return {
        'children': [
          {'id': 7, 'name': 'Test'},
        ],
      };
    }
    if (path.startsWith('workspace/forms/changes/')) {
      return {
        'fields': [
          for (final name in [
            'child',
            'time',
            'notes',
            'wet',
            'solid',
            'color',
            if (creamSupported) 'rash_cream',
            if (rashSupported) 'rash_severity',
          ])
            {'name': name, 'value': '', 'type': 'text'},
        ],
      };
    }
    if (path.startsWith('upcoming/')) {
      return {'doses': [], 'server_now': bathNow.toIso8601String()};
    }
    if (path.startsWith('workspace/history/')) {
      return {
        'records': [
          {
            'id': 'baths:1',
            'kind': 'baths',
            'label': 'Bath',
            'at': bathNow.toIso8601String(),
            'child_id': 7,
            'edit_path': '/baths/1/',
            'notes': '',
            'details': [],
          },
        ],
        'count': 1,
        'page_size': 20,
      };
    }
    return {'rows': [], 'count': 0, 'page_size': 20};
  }
}

void main() {
  mockReminderChannel();
  testWidgets(
    'home opens native bath and preserves its distinct history icon',
    (tester) async {
      final api = DiaperApi();
      addTearDown(api.close);
      final storage = BathMemoryStorage();
      await storage.write('reminder-permission-offered-v1', {'offered': true});
      final store = ApiCareStore(api, storage: storage);
      await store.initialize();
      addTearDown(store.dispose);
      expect(store.entries.single.resource, 'baths');
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CareScreen(
            store: store,
            theme: ThemeMode.light,
            onTheme: (_) {},
            onLocale: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('open-bath')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('open-bath')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('open-bath')));
      await tester.pumpAndSettle();
      expect(find.byType(BathScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(BathScreen), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Recent care'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byIcon(Icons.bathtub_outlined), findsWidgets);
      await tester.pumpWidget(const SizedBox());
    },
  );
  test(
    'cream persists in scoped drafts and only sends supported field',
    () async {
      final api = DiaperApi();
      final storage = BathMemoryStorage();
      final store = ApiCareStore(api, storage: storage);
      addTearDown(api.close);
      addTearDown(store.dispose);
      await store.initialize();
      store.setDiaper(wet: true, rashCream: true);
      await store.persistDrafts();
      final restored = ApiCareStore(api, storage: storage);
      await restored.initialize();
      expect(restored.draft(CareKind.diaper).rashCream, isTrue);
      restored.dispose();
      await store.save(CareKind.diaper);
      expect(api.writes.last['rash_cream'], isTrue);
      expect(store.draft(CareKind.diaper).rashCream, isFalse);
      store.setDiaper(wet: true, rashCream: false);
      await store.save(CareKind.diaper);
      expect(api.writes.last['rash_cream'], isFalse);
      api.creamSupported = false;
      store.setDiaper(wet: true);
      await store.save(CareKind.diaper);
      expect(api.writes.last.containsKey('rash_cream'), isFalse);
      final count = api.writes.length;
      store.setDiaper(wet: true, rashCream: true);
      await expectLater(
        store.save(CareKind.diaper),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 501)),
      );
      expect(api.writes.length, count);
      expect(store.draft(CareKind.diaper).rashCream, isTrue);
    },
  );
  test('rash draft, optional clear and old server compatibility', () async {
    final api = DiaperApi();
    final storage = BathMemoryStorage();
    final store = ApiCareStore(api, storage: storage);
    addTearDown(api.close);
    addTearDown(store.dispose);
    await store.initialize();
    expect(store.draft(CareKind.diaper).rashSeverity, '');
    for (final level in ['mild', 'moderate', 'severe']) {
      store.setDiaper(wet: true, rashSeverity: level);
      await store.persistDrafts();
      final restored = ApiCareStore(api, storage: storage);
      await restored.initialize();
      expect(restored.draft(CareKind.diaper).rashSeverity, level);
      restored.dispose();
      await store.save(CareKind.diaper);
      expect(api.writes.last['rash_severity'], level);
      expect(store.draft(CareKind.diaper).rashSeverity, '');
    }
    store.setDiaper(wet: true, rashSeverity: 'mild');
    store.setDiaper(rashSeverity: '');
    await store.save(CareKind.diaper);
    expect(api.writes.last['rash_severity'], '');
    api.rashSupported = false;
    store.setDiaper(wet: true, rashSeverity: 'moderate');
    final count = api.writes.length;
    await expectLater(
      store.save(CareKind.diaper),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 501)),
    );
    expect(api.writes.length, count);
    expect(store.draft(CareKind.diaper).rashSeverity, 'moderate');
    store.setDiaper(rashSeverity: '');
    await store.save(CareKind.diaper);
    expect(api.writes.last.containsKey('rash_severity'), false);
  });
  testWidgets(
    'section links are allowlisted and unsupported field is explained',
    (tester) async {
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        PlatformBrowser.channel,
        (call) async {
          calls.add(call.arguments as String);
          return null;
        },
      );
      await PlatformBrowser.openSection(
        'https://bath.invalid/buddy',
        'custom-activities',
      );
      expect(calls.single, 'https://bath.invalid/buddy/#/custom-activities');
      await expectLater(
        PlatformBrowser.openSection(
          'https://bath.invalid',
          'https://other.invalid',
        ),
        throwsFormatException,
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Text(
              apiErrorMessage(
                const ApiException(501),
                AppLocalizations.of(context)!,
              ),
            ),
          ),
        ),
      );
      expect(find.textContaining('server'), findsWidgets);
    },
  );
}
