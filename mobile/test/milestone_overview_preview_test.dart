import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/app.dart';
import 'milestone_test.dart' as support;
import 'milestone_navigation_test.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'overview milestone preview $dark',
      (tester) async {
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
          {...support.row(), 'text': 'Eleva a cabeça de bruços.'},
        ];
        final care = NavigationCare(api);
        await tester.pumpWidget(
          RepaintBoundary(
            key: const Key('overview'),
            child: BabyBuddyApp(
              store: care,
              initialLocale: const Locale('pt'),
              initialTheme: dark ? ThemeMode.dark : ThemeMode.light,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Ver marcos'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(const Key('overview')),
          matchesGoldenFile(
            'previews/milestone-overview-${dark ? 'dark' : 'light'}.png',
          ),
        );
        await tester.pumpWidget(const SizedBox());
        care.dispose();
        api.close();
      },
      skip: !const bool.fromEnvironment('PREVIEW'),
    );
  }
}
