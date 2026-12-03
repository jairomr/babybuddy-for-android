import 'package:babybuddy_mobile/app/app.dart';
import 'support/navigation_fakes.dart';
import 'support/reminder_channel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/theme.dart';
import 'package:babybuddy_mobile/core/care_icon.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/summary/summary_panel.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/summary_fakes.dart';
import 'support/countdown_fakes.dart';

void main() {
  mockReminderChannel();
  testWidgets('summary is reachable from bottom navigation', (tester) async {
    final api = NavigationApi();
    addTearDown(api.close);
    final care = NavigationCare(api);
    await care.initialize();
    await care.storage.write('reminder-permission-offered-v1', {
      'offered': true,
    });
    addTearDown(care.dispose);
    await tester.pumpWidget(
      BabyBuddyApp(store: care, initialLocale: const Locale('pt')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, 'Resumo'));
    await tester.pumpAndSettle();
    expect(find.byType(SummaryPanel), findsOneWidget);
    expect(find.text('Mamadas e alimentação'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  for (final dark in [false, true]) {
    testWidgets(
      'interval colors follow child settings and refresh on resume in $dark',
      (tester) async {
        final api = SummaryFakeApi();
        addTearDown(api.close);
        final care = ApiCareStore(api, storage: CountdownMemoryStorage())
          ..childId = '7';
        addTearDown(care.dispose);
        await care.reminders.gaps.update((data) {
          data['7'] = {'feedingMinutes': 270, 'diaperMinutes': 90};
          data['8'] = {'feedingMinutes': 10};
        });
        final theme = careTheme(dark ? Brightness.dark : Brightness.light);
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: theme,
            home: Scaffold(
              body: SingleChildScrollView(child: SummaryPanel(care: care)),
            ),
          ),
        );
        await tester.pumpAndSettle();
        Color? color(String kind) => tester
            .widget<Text>(find.byKey(Key('summary-elapsed-$kind')))
            .style!
            .color;
        expect(
          color('feedings'),
          dark ? const Color(0xffffd54f) : const Color(0xff8a6500),
        );
        expect(
          color('changes'),
          dark ? const Color(0xffff8a80) : const Color(0xffb3261e),
        );
        expect(color('sleep'), theme.colorScheme.primary);
        await care.reminders.gaps.update(
          (data) => data['7'] = {'feedingMinutes': 300},
        );
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(color('feedings'), theme.colorScheme.primary);
        expect(color('changes'), theme.colorScheme.primary);
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets(
      'summary keeps original icons and daily counts in ${dark ? 'dark' : 'light'}',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final api = SummaryFakeApi();
        addTearDown(api.close);
        final care = ApiCareStore(api)..childId = '7';
        addTearDown(care.dispose);
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.5)),
              child: child!,
            ),
            theme: careTheme(dark ? Brightness.dark : Brightness.light),
            home: Scaffold(
              body: ListView(children: [SummaryPanel(care: care)]),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Mamadas e alimentação'), findsOneWidget);
        expect(find.text('30'), findsOneWidget);
        expect(find.byType(CareIcon), findsWidgets);
        expect(find.text('3 h 45 min'), findsOneWidget);
        expect(tester.takeException(), isNull);
        final card = find.byKey(const Key('summary-feedings'));
        final element = tester.element(card);
        api.fail = true;
        await tester.tap(find.byTooltip('Atualizar'));
        await tester.pumpAndSettle();
        expect(tester.element(card), same(element));
        expect(find.text('30'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
