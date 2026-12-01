import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/theme.dart';
import 'package:babybuddy_mobile/features/milestones/milestone_screen.dart';
import 'package:babybuddy_mobile/features/milestones/milestone_store.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'milestone_test.dart' as support;

void main() {
  Future<MilestoneStore> show(
    WidgetTester tester,
    support.MilestoneApi api, {
    bool dark = false,
  }) async {
    final store = MilestoneStore(api, '7', clock: () => support.today);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('preview'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: careTheme(dark ? Brightness.dark : Brightness.light),
          home: MilestoneScreen(store: store, childName: 'Criança de teste'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return store;
  }

  testWidgets('mark today moves card to achieved filter', (tester) async {
    final api = support.MilestoneApi();
    await show(tester, api);
    await tester.ensureVisible(find.text('Marcar como atingido'));
    await tester.tap(find.text('Marcar como atingido'));
    await tester.pumpAndSettle();
    expect(find.text('Lifts head'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('milestones-pending')));
    await tester.tap(find.byKey(const Key('milestones-pending')));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum marco nesta seleção.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('milestones-achieved')));
    await tester.pumpAndSettle();
    expect(find.text('Lifts head'), findsOneWidget);
    await tester.tap(find.byTooltip('Atualizar marcos'));
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('seen before supports cancel and confirmation', (tester) async {
    final api = support.MilestoneApi();
    await show(tester, api);
    await tester.ensureVisible(find.text('Visto antes'));
    await tester.tap(find.text('Visto antes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(api.writes, 0);
    await tester.ensureVisible(find.text('Visto antes'));
    await tester.tap(find.text('Visto antes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(api.writes, 1);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('permissions and failures disable writes and show errors', (
    tester,
  ) async {
    final api = support.MilestoneApi()..allowed = false;
    final store = await show(tester, api);
    expect(
      tester
          .widget<FilledButton>(
            find.byWidgetPredicate((widget) => widget is FilledButton),
          )
          .onPressed,
      isNull,
    );
    api.readError = const ApiException(403);
    await store.refresh();
    await tester.pumpAndSettle();
    expect(store.error, isNotNull);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
    'quick action records today even while viewing an earlier month',
    (tester) async {
      final api = support.MilestoneApi();
      api.rows = [
        support.row(start: '2026-09-01', end: '2026-09-30', status: 'overdue'),
      ];
      await show(tester, api);
      await tester.tap(find.byKey(const Key('milestone-previous')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Marcar como atingido'));
      await tester.tap(find.text('Marcar como atingido'));
      await tester.pumpAndSettle();
      expect(api.written!['day'], '2026-11-30');
      expect(
        find.text('Este marco foi atingido depois do período selecionado.'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );
  for (final dark in [false, true]) {
    testWidgets('milestone preview $dark', (tester) async {
      await tester.runAsync(() async {
        for (final entry in {
          'Roboto': 'Roboto-Regular.ttf',
          'MaterialIcons': 'MaterialIcons-Regular.otf',
        }.entries) {
          final loader = FontLoader(entry.key)
            ..addFont(
              File(
                '/sdks/flutter/bin/cache/artifacts/material_fonts/${entry.value}',
              ).readAsBytes().then(ByteData.sublistView),
            );
          await loader.load();
        }
      });
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = support.MilestoneApi();
      api.rows = [
        {
          ...support.row(),
          'text': 'Levanta a cabeça quando está de bruços',
          'source': 'Ministério da Saúde — Brasil',
        },
      ];
      await show(tester, api, dark: dark);
      await expectLater(
        find.byKey(const Key('preview')),
        matchesGoldenFile('previews/milestones-${dark ? 'dark' : 'light'}.png'),
      );
      await tester.pumpWidget(const SizedBox());
    }, skip: !const bool.fromEnvironment('PREVIEW'));
  }
}
