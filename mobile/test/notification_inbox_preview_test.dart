import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/theme.dart';
import 'package:babybuddy_mobile/features/reminders/notification_inbox.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'notification_inbox_test.dart' show notificationFixture;

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'notification inbox preview $dark',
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
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              ReminderService.channel,
              (call) async => call.method == 'notificationHistory'
                  ? [
                      notificationFixture(),
                      {
                        ...notificationFixture(),
                        'key': 's|u|2',
                        'title': 'Prazo da contagem encerrado',
                        'body': 'Arroto • Criança de teste',
                        'read': true,
                      },
                    ]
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
              debugShowCheckedModeBanner: false,
              theme: careTheme(dark ? Brightness.dark : Brightness.light),
              locale: const Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                appBar: AppBar(
                  title: const Text('babybuddy.'),
                  actions: [
                    const NotificationBell(scope: 's|u'),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(const Key('preview')),
          matchesGoldenFile(
            'previews/notification-bell-${dark ? 'dark' : 'light'}.png',
          ),
        );
        await tester.tap(find.byKey(const Key('notification-bell')));
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(const Key('preview')),
          matchesGoldenFile(
            'previews/notification-inbox-${dark ? 'dark' : 'light'}.png',
          ),
        );
        await tester.pumpWidget(const SizedBox());
      },
      skip: !const bool.fromEnvironment('PREVIEW'),
    );
  }
}
