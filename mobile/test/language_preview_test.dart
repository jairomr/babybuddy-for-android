import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/app.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'support/reminder_channel.dart';

void main() {
  mockReminderChannel();
  for (final dark in [false, true]) {
    testWidgets(
      'language select preview $dark',
      (tester) async {
        await tester.runAsync(() async {
          for (final entry in {
            'Roboto': 'Roboto-Regular.ttf',
            'MaterialIcons': 'MaterialIcons-Regular.otf',
          }.entries) {
            await (FontLoader(entry.key)..addFont(
                  File(
                    '/sdks/flutter/bin/cache/artifacts/material_fonts/${entry.value}',
                  ).readAsBytes().then(ByteData.sublistView),
                ))
                .load();
          }
        });
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final store = CareStore(clock: () => DateTime(2026, 12, 1, 12));
        addTearDown(store.dispose);
        await tester.pumpWidget(
          RepaintBoundary(
            key: const Key('preview'),
            child: BabyBuddyApp(
              store: store,
              initialLocale: const Locale('es'),
              initialTheme: dark ? ThemeMode.dark : ThemeMode.light,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.tune_rounded));
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(const Key('preview')),
          matchesGoldenFile(
            'previews/language-select-${dark ? 'dark' : 'light'}.png',
          ),
        );
        await tester.pumpWidget(const SizedBox());
      },
      skip: !const bool.fromEnvironment('PREVIEW'),
    );
  }
}
