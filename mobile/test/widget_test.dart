import 'support/test_care_store.dart';
import 'support/reminder_channel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/app.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/session/session_gate.dart';
import 'package:babybuddy_mobile/features/session/session_storage.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';

Future<CareStore> launch(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  ThemeMode theme = ThemeMode.light,
  double scale = 1,
  CareStore? store,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  store ??= TestCareStore(clock: () => DateTime(2026, 11, 29, 12));
  addTearDown(store.dispose);
  await tester.pumpWidget(
    BabyBuddyApp(
      store: store,
      initialLocale: const Locale('pt'),
      initialTheme: theme,
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

class EmptySessionStorage extends SessionStorage {
  @override
  Future<Map<String, dynamic>?> read(String key) async => null;
}

void main() {
  mockReminderChannel();
  testWidgets('login requests server address and credentials inside the app', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SessionGate(
          theme: ThemeMode.light,
          onTheme: (_) {},
          onLocale: (_) {},
          storage: EmptySessionStorage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Endereço do servidor'), findsOneWidget);
    expect(find.text('Usuário'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);
    expect(find.text('Bia'), findsNothing);
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(find.text('Campo obrigatório'), findsNWidgets(3));
  });
  testWidgets(
    'diaper color survives child switch and is saved with wet and solid',
    (tester) async {
      final store = await launch(tester);
      await tester.scrollUntilVisible(
        find.byKey(const Key('diaper-color-green')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('diaper-color-green')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('diaper-color-green')));
      await tester.pumpAndSettle();
      expect(store.draft(CareKind.diaper).color, 'green');
      await tester.ensureVisible(find.byKey(const Key('rash-cream-true')));
      await tester.tap(find.byKey(const Key('rash-cream-true')));
      await tester.pumpAndSettle();
      expect(store.draft(CareKind.diaper).rashCream, isTrue);
      store.selectChild('leo');
      expect(store.draft(CareKind.diaper).color, '');
      store.selectChild('bia');
      store.setDiaper(wet: true, solid: true);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('save-diaper')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('save-diaper')));
      await tester.pumpAndSettle();
      expect(store.entries.single.color, 'green');
      expect(store.entries.single.rashCream, isTrue);
      expect(store.entries.single.wet && store.entries.single.solid, isTrue);
      expect(store.draft(CareKind.diaper).color, '');
    },
  );
  testWidgets('home exposes preserved feeding artwork and no demo label', (
    tester,
  ) async {
    await launch(tester);
    expect(find.text('DEMONSTRAÇÃO'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Um dia de cada vez.'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Um dia de cada vez.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('timer-feeding')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('timer-feeding')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('feeding can be started, cancelled with draft, then completed', (
    tester,
  ) async {
    final store = await launch(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('timer-feeding')),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('timer-feeding')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('timer-feeding')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leite materno'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Direito'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Direito'));
    await tester.enterText(find.byType(TextFormField).last, 'Sample note');
    await tester.ensureVisible(find.byTooltip('Fechar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Fechar'));
    await tester.pumpAndSettle();
    expect(store.entries, isEmpty);
    expect(store.startedAt(CareKind.feeding), isNotNull);
    await tester.scrollUntilVisible(
      find.byKey(const Key('timer-feeding')),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('timer-feeding')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('save-care')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-care')));
    await tester.pumpAndSettle();
    expect(store.entries.single.method, FeedingMethod.right);
    expect(store.entries.single.notes, 'Sample note');
    expect(store.startedAt(CareKind.feeding), isNull);
    expect(tester.takeException(), isNull);
  });
  testWidgets('given now needs two taps and cancel does not record', (
    tester,
  ) async {
    final store = await launch(tester);
    await tester.tap(find.text('Remédios').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dei agora').first);
    await tester.pumpAndSettle();
    expect(store.entries, isEmpty);
    await tester.ensureVisible(find.text('Cancelar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(store.entries, isEmpty);
    await tester.ensureVisible(find.text('Dei agora').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dei agora').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Confirmar administração'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar administração'));
    await tester.pumpAndSettle();
    expect(store.entries.single.kind, CareKind.medication);
    expect(find.textContaining('Dada às'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('earlier mode requires an explicit time', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Remédios').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Já dei antes').first);
    await tester.pumpAndSettle();
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Confirmar administração'),
    );
    expect(button.onPressed, isNull);
    expect(find.text('Escolher horário real'), findsOneWidget);
  });
  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('narrow layout and large text work in ${theme.name}', (
      tester,
    ) async {
      await launch(
        tester,
        size: const Size(320, 740),
        scale: 1.5,
        theme: theme,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Remédios').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Resumo').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
