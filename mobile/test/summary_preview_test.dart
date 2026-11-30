import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/theme.dart';
import 'package:babybuddy_mobile/core/care_icon.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/summary/summary_panel.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/summary_fakes.dart';
import 'support/countdown_fakes.dart';
import 'package:babybuddy_mobile/features/reminders/care_gap_settings_screen.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'summary preview ${dark ? 'dark' : 'light'}',
      (tester) async {
        await tester.runAsync(() async {
          for (final font in {
            'Roboto': 'Roboto-Regular.ttf',
            'MaterialIcons': 'MaterialIcons-Regular.otf',
          }.entries) {
            final loader = FontLoader(font.key);
            loader.addFont(
              File(
                '/sdks/flutter/bin/cache/artifacts/material_fonts/${font.value}',
              ).readAsBytes().then((data) => ByteData.sublistView(data)),
            );
            await loader.load();
          }
        });
        tester.view.physicalSize = const Size(390, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final api = SummaryFakeApi();
        addTearDown(api.close);
        api.activities.removeRange(6, 30);
        final care = ApiCareStore(api, storage: CountdownMemoryStorage())
          ..childId = '7';
        await care.reminders.gaps.update(
          (data) => data['7'] = {'feedingMinutes': 270, 'diaperMinutes': 90},
        );
        addTearDown(care.dispose);
        await tester.pumpWidget(
          RepaintBoundary(
            key: const Key('summary-preview'),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: const Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: careTheme(dark ? Brightness.dark : Brightness.light),
              home: Scaffold(
                appBar: AppBar(title: const Text('Maria Morgana')),
                body: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [SummaryPanel(care: care)],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          final context = tester.element(find.byType(SummaryPanel));
          for (final path in CareIcon.paths.values) {
            await precacheImage(AssetImage(path), context);
          }
        });
        await tester.pump();
        await expectLater(
          find.byKey(const Key('summary-preview')),
          matchesGoldenFile('previews/summary-${dark ? 'dark' : 'light'}.png'),
        );
        await tester.ensureVisible(find.byKey(const Key('summary-notes')));
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(const Key('summary-preview')),
          matchesGoldenFile(
            'previews/summary-bottom-${dark ? 'dark' : 'light'}.png',
          ),
        );
        final service = ReminderService(api, storage: CountdownMemoryStorage());
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              ReminderService.channel,
              (call) async => call.method == 'status'
                  ? {'enabled': true, 'allowed': true, 'exact': true}
                  : null,
            );
        addTearDown(
          () => TestDefaultBinaryMessengerBinding
              .instance
              .defaultBinaryMessenger
              .setMockMethodCallHandler(ReminderService.channel, null),
        );
        await tester.pumpWidget(
          RepaintBoundary(
            key: const Key('gap-preview'),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: const Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: careTheme(dark ? Brightness.dark : Brightness.light),
              home: CareGapSettingsScreen(
                service: service,
                childId: '7',
                childName: 'Criança de teste',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(const Key('gap-preview')),
          matchesGoldenFile(
            'previews/gap-settings-${dark ? 'dark' : 'light'}.png',
          ),
        );
        await tester.pumpWidget(const SizedBox());
      },
      skip: !const bool.fromEnvironment('PREVIEW'),
    );
  }
}
