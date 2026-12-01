import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/app.dart';
import 'support/navigation_fakes.dart';
import 'support/reminder_channel.dart';

void main() {
  mockReminderChannel();
  for (final portrait in [false, true]) {
    for (final dark in [false, true]) {
      testWidgets(
        'tablet preview portrait=$portrait dark=$dark',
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
          tester.view.physicalSize = portrait
              ? const Size(800, 1280)
              : const Size(1280, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final api = NavigationApi();
          addTearDown(api.close);
          final care = NavigationCare(api);
          addTearDown(care.dispose);
          await care.initialize();
          await care.storage.write('reminder-permission-offered-v1', {
            'offered': true,
          });
          await tester.pumpWidget(
            RepaintBoundary(
              key: const Key('preview'),
              child: BabyBuddyApp(
                store: care,
                initialLocale: const Locale('pt'),
                initialTheme: dark ? ThemeMode.dark : ThemeMode.light,
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.runAsync(() async {
            final manifest = await AssetManifest.loadFromAssetBundle(
              rootBundle,
            );
            final context = tester.element(find.byType(Scaffold).first);
            for (final path in manifest.listAssets().where(
              (p) => p.startsWith('assets/icons/'),
            )) {
              await precacheImage(AssetImage(path), context);
            }
          });
          await tester.pumpAndSettle();
          Future<void> capture(String name) async => expectLater(
            find.byKey(const Key('preview')),
            matchesGoldenFile(
              'previews/tablet-${portrait ? 'portrait' : 'landscape'}-$name-${dark ? 'dark' : 'light'}.png',
            ),
          );
          await capture('today');
          await tester.ensureVisible(find.byKey(const Key('quick-food')));
          await tester.pumpAndSettle();
          await capture('care');
          await tester.tap(find.text('Atividades').last);
          await tester.pumpAndSettle();
          await capture('activities-shortcuts');
          await tester.tap(find.text('Resumo').last);
          await tester.pumpAndSettle();
          await capture('summary-journal');
          await tester.ensureVisible(find.text('Diário'));
          await tester.pumpAndSettle();
          await capture('journal-combined');
          await tester.tap(find.byKey(const Key('open-calendar')));
          await tester.pumpAndSettle();
          await capture('weekly-calendar');
          await tester.tap(find.text('Novo evento'));
          await tester.pumpAndSettle();
          await capture('event-form');
          await tester.pumpWidget(const SizedBox());
        },
        skip: !const bool.fromEnvironment('PREVIEW'),
      );
    }
  }
}
