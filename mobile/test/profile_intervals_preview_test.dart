import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/theme.dart';
import 'package:babybuddy_mobile/features/reminders/care_gap_settings_screen.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'care_gap_settings_test.dart' show GapApi;
import 'support/countdown_fakes.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'profile intervals preview $dark',
      (tester) async {
        await tester.runAsync(() async {
          for (final e in {
            'Roboto': 'Roboto-Regular.ttf',
            'MaterialIcons': 'MaterialIcons-Regular.otf',
          }.entries) {
            await (FontLoader(e.key)..addFont(
                  File(
                    '/sdks/flutter/bin/cache/artifacts/material_fonts/${e.value}',
                  ).readAsBytes().then(ByteData.sublistView),
                ))
                .load();
          }
        });
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final api = GapApi();
        addTearDown(api.close);
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              ReminderService.channel,
              (call) async => call.method == 'status'
                  ? {'enabled': false, 'allowed': true, 'exact': true}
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
            key: const Key('preview'),
            child: MaterialApp(
              theme: careTheme(dark ? Brightness.dark : Brightness.light),
              locale: const Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: CareGapSettingsScreen(
                service: ReminderService(
                  api,
                  storage: CountdownMemoryStorage(),
                ),
                childId: '7',
                childName: 'Criança de teste',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(const Key('preview')),
          matchesGoldenFile(
            'previews/profile-intervals-${dark ? 'dark' : 'light'}.png',
          ),
        );
      },
      skip: !const bool.fromEnvironment('PREVIEW'),
    );
  }
}
