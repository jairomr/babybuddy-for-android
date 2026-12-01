import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/theme.dart';
import 'package:babybuddy_mobile/features/baths/bath_store.dart';
import 'package:babybuddy_mobile/features/baths/bath_screen.dart';
import 'package:babybuddy_mobile/features/baths/bath_overview.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/bath_fakes.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets('bath time notes history and optional empty save in $dark', (
      tester,
    ) async {
      final api = BathFakeApi();
      addTearDown(api.close);
      final store = BathStore(
        api,
        '7',
        storage: BathMemoryStorage(),
        clock: () => bathNow,
      );
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: careTheme(dark ? Brightness.dark : Brightness.light),
          home: BathScreen(store: store, childName: 'Test'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Observações (opcional)'), findsOneWidget);
      expect(find.text('Observed'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('bath-notes')), 'Calm');
      await tester.tap(find.byKey(const Key('save-bath')));
      await tester.pumpAndSettle();
      expect(api.writes.single['notes'], 'Calm');
      expect(find.text('Banho registrado'), findsOneWidget);
      await tester.tap(find.text('Próximo'));
      await tester.pumpAndSettle();
      expect(store.page, 2);
      await tester.tap(find.text('Anterior'));
      await tester.pumpAndSettle();
      expect(store.page, 1);
      await tester.tap(find.byKey(const Key('bath-time')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('bath-time')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 30));
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Tentar novamente'));
      await tester.pumpAndSettle();
      api.writeFailure = const ApiException(0, uncertain: true);
      await tester.tap(find.byKey(const Key('save-bath')));
      await tester.pumpAndSettle();
      expect(store.uncertain, isTrue);
      await tester.tap(find.text('Conferi: este banho não foi salvo'));
      await tester.pumpAndSettle();
      expect(store.uncertain, isFalse);
      api.writeFailure = null;
      api.empty = true;
      await tester.ensureVisible(find.text('Tentar novamente'));
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();
      expect(find.text('Nenhum banho registrado.'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }
  testWidgets('overview refresh and unavailable screen', (tester) async {
    final api = BathFakeApi();
    addTearDown(api.close);
    var opens = 0;
    Widget app(Widget home) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );
    await tester.pumpWidget(
      app(
        BathOverview(
          store: BathStore(
            api,
            '7',
            storage: BathMemoryStorage(),
            clock: () => bathNow,
          ),
          open: () async {
            opens++;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Time since last bath'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('open-bath')),
        matching: find.textContaining('Time since last bath'),
      ),
      findsOneWidget,
    );
    // The elapsed-time text itself belongs to the same tappable control.
    await tester.tap(find.textContaining('Time since last bath'));
    await tester.pumpAndSettle();
    expect(opens, 1);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    api.supported = false;
    await tester.pumpWidget(
      app(
        BathScreen(
          store: BathStore(
            api,
            '7',
            storage: BathMemoryStorage(),
            clock: () => bathNow,
          ),
          childName: 'Test',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('save-bath')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
