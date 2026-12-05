import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/app.dart';
import 'package:babybuddy_mobile/app/theme.dart';
import 'package:babybuddy_mobile/features/health/health_editor.dart';
import 'package:babybuddy_mobile/features/health/health_history.dart';
import 'package:babybuddy_mobile/features/health/health_kind.dart';
import 'package:babybuddy_mobile/features/health/health_store.dart';
import 'package:babybuddy_mobile/features/health/metrics_panel.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/health_fakes.dart';
import 'support/bath_fakes.dart';
import 'support/navigation_fakes.dart';
import 'support/reminder_channel.dart';

Widget healthApp(Widget home, {bool dark = false, double scale = 1}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: careTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: home,
    );

void main() {
  mockReminderChannel();
  for (final dark in [false, true]) {
    testWidgets(
      'weight history displays the estimate beside measured weight $dark',
      (tester) async {
        final api = HealthFakeApi()..showWeightEstimate = true;
        addTearDown(api.close);
        await tester.pumpWidget(
          healthApp(
            HealthHistoryScreen(
              store: HealthHistoryStore(api, '7', HealthKind.weight),
              childName: 'Criança de teste',
            ),
            dark: dark,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Peso estimado'), findsOneWidget);
        expect(find.text('3,53 kg'), findsOneWidget);
        expect(find.text('Última medição'), findsOneWidget);
        expect(find.text('3,45 kg'), findsOneWidget);
        expect(api.healthWrites, isEmpty);
        expect(
          api.healthReads.where((path) => path.contains('diaper-inventory')),
          isEmpty,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
    testWidgets(
      'incident direct choices persist and save without required intensity $dark',
      (tester) async {
        final api = HealthFakeApi();
        addTearDown(api.close);
        final store = HealthRecordStore(
          api,
          '7',
          HealthKind.incident,
          storage: BathMemoryStorage(),
          clock: () => healthNow,
        );
        await tester.pumpWidget(
          healthApp(
            HealthEditor(store: store, childName: 'Criança de teste'),
            dark: dark,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<FilledButton>(find.byKey(const Key('health-save')))
              .onPressed,
          isNull,
        );
        await tester.tap(find.byKey(const Key('health-situation-2')));
        await tester.tap(find.byKey(const Key('health-intensity-mild')));
        await tester.pump();
        expect(store.value('intensity'), 'mild');
        await tester.tap(find.byKey(const Key('health-intensity-mild')));
        expect(store.value('intensity'), '');
        await tester.enterText(
          find.byKey(const Key('health-notes')),
          'Observed',
        );
        await tester.ensureVisible(find.byKey(const Key('health-save')));
        await tester.tap(find.byKey(const Key('health-save')));
        await tester.pumpAndSettle();
        expect(api.healthWrites.single['situation'], '2');
        expect(api.healthWrites.single['intensity'], '');
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
  testWidgets(
    'home shortcut, summary switch, history filter and child isolation',
    (tester) async {
      tester.view.physicalSize = const Size(430, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = HealthFakeApi();
      addTearDown(api.close);
      final care = NavigationCare(api);
      addTearDown(care.dispose);
      await care.initialize();
      await care.storage.write('reminder-permission-offered-v1', {
        'offered': true,
      });
      await tester.pumpWidget(
        BabyBuddyApp(store: care, initialLocale: const Locale('pt', 'BR')),
      );
      await tester.pumpAndSettle();
      final incident = find.byKey(const Key('quick-incident'));
      await tester.dragUntilVisible(
        incident.hitTestable(),
        find.byType(Scrollable).first,
        const Offset(0, -350),
      );
      await tester.pumpAndSettle();
      await tester.tap(incident);
      await tester.pumpAndSettle();
      expect(find.byType(HealthEditor), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Resumo').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Métricas').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Métricas').first);
      await tester.pumpAndSettle();
      expect(find.byType(MetricsPanel), findsOneWidget);
      expect(find.text('6,2 kg'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('register-weight')));
      await tester.tap(find.byKey(const Key('register-weight')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('health-value')), '6,4');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('register-weight')));
      await tester.pumpAndSettle();
      expect(find.text('6,4'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await care.selectChild('8');
      await tester.pumpAndSettle();
      expect(
        api.healthReads,
        contains('workspace/resources/weight/?child_id=8&page=1'),
      );
      await tester.ensureVisible(find.byKey(const Key('register-weight')));
      await tester.tap(find.byKey(const Key('register-weight')));
      await tester.pumpAndSettle();
      expect(find.text('6,4'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('summary-sections')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Diário'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Diário'));
      await tester.pumpAndSettle();
      final filter = find.byKey(const Key('journal-incidents'));
      await tester.dragUntilVisible(
        filter.hitTestable(),
        find.byType(Scrollable).first,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('journal-incidents')));
      await tester.pumpAndSettle();
      expect(
        api.healthReads,
        contains('workspace/resources/incidents/?child_id=8&page=1'),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'small window and enlarged font keep metric input and history usable',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = HealthFakeApi();
      addTearDown(api.close);
      await tester.pumpWidget(
        healthApp(
          HealthEditor(
            store: HealthRecordStore(
              api,
              '7',
              HealthKind.head,
              storage: BathMemoryStorage(),
            ),
            childName: 'Criança de teste',
          ),
          scale: 1.8,
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('health-value')), '41,2');
      await tester.scrollUntilVisible(
        find.byKey(const Key('health-save')),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
