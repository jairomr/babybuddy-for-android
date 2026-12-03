import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_screen.dart';
import 'package:babybuddy_mobile/features/care/care_editor.dart';
import 'package:babybuddy_mobile/features/home_widgets/home_widgets.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'feeding_catalog_test.dart' show FeedingApi;
import 'support/bath_fakes.dart';
import 'support/reminder_channel.dart';

class WidgetRoutingApi extends FeedingApi {
  bool removeChildOnReload = false;
  int dashboardReads = 0;
  WidgetRoutingApi() {
    username = 'parent';
  }
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path == 'dashboard/') {
      dashboardReads++;
      return {
        'children': [
          {'id': 7, 'name': 'First'},
          if (!removeChildOnReload || dashboardReads < 3)
            {'id': 8, 'name': 'Second'},
        ],
      };
    }
    return super.request(path, json: json, form: form);
  }
}

void main() {
  mockReminderChannel();
  Map<String, dynamic>? pending;
  setUp(() {
    pending = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(HomeWidgets.channel, (call) async {
          if (call.method == 'consume') {
            final result = pending;
            pending = null;
            return result;
          }
          return null;
        });
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(HomeWidgets.channel, null);
  });
  Future<ApiCareStore> launch(
    WidgetTester tester, {
    String action = 'child',
    String? scope,
    bool removeChildOnReload = false,
  }) async {
    final api = WidgetRoutingApi()..removeChildOnReload = removeChildOnReload;
    addTearDown(api.close);
    final storage = BathMemoryStorage();
    await storage.write('reminder-permission-offered-v1', {'offered': true});
    final store = ApiCareStore(api, storage: storage);
    addTearDown(store.dispose);
    await store.initialize();
    pending = {
      'scope': scope ?? HomeWidgets.scope(store),
      'child': '8',
      'action': action,
    };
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
    return store;
  }

  testWidgets(
    'cold child shortcut and warm food action select intended child without writes',
    (tester) async {
      final store = await launch(tester);
      expect(store.childId, '8');
      pending = {
        'scope': HomeWidgets.scope(store),
        'child': '7',
        'action': 'food',
      };
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(store.childId, '7');
      expect(
        tester.widget<CareEditor>(find.byType(CareEditor)).quickFood,
        true,
      );
      expect((store.api as WidgetRoutingApi).writes, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('shortcut from another account never changes selected child', (
    tester,
  ) async {
    final store = await launch(tester, scope: 'other');
    expect(store.childId, '7');
    expect(find.byType(CareEditor), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
    'child removed during reload does not open form for fallback child',
    (tester) async {
      final store = await launch(
        tester,
        action: 'food',
        removeChildOnReload: true,
      );
      expect(store.childId, '7');
      expect(find.byType(CareEditor), findsNothing);
      expect((store.api as WidgetRoutingApi).writes, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
