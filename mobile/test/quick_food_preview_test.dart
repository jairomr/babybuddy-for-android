import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/theme.dart';
import 'package:babybuddy_mobile/app/app.dart';
import 'package:babybuddy_mobile/features/care/care_editor.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/feeding/feeding_options.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'feeding_catalog_widget_test.dart' show CatalogStore;

void main() {
  for (final dark in [false, true]) {
    testWidgets('quick food preview $dark', (tester) async {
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
      final store = CatalogStore();
      addTearDown(store.dispose);

      store.foodDraft()
        ..food = Food.solidFood
        ..method = FeedingMethod.parentFed;
      store.foodDraft().portions.add(
        FoodPortion('Maçã', amount: '30', unit: 'g', rating: 5),
      );
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('preview'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: careTheme(dark ? Brightness.dark : Brightness.light),
            home: Scaffold(
              body: CareEditor(
                store: store,
                kind: CareKind.feeding,
                quickFood: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final context = tester.element(find.byType(CareEditor));
        for (final path in [
          'assets/icons/breast.png',
          'assets/legacy_icons/solid_food.png',
        ]) {
          await precacheImage(AssetImage(path), context);
        }
      });
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('preview')),
        matchesGoldenFile('previews/quick-food-${dark ? 'dark' : 'light'}.png'),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('home-preview'),
          child: BabyBuddyApp(
            store: store,
            initialLocale: const Locale('pt'),
            initialTheme: dark ? ThemeMode.dark : ThemeMode.light,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('quick-food')),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.runAsync(() async {
        final context = tester.element(find.byKey(const Key('quick-food')));
        await precacheImage(
          const AssetImage('assets/legacy_icons/solid_food.png'),
          context,
        );
      });
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('home-preview')),
        matchesGoldenFile(
          'previews/quick-food-home-${dark ? 'dark' : 'light'}.png',
        ),
      );
      await tester.pumpWidget(const SizedBox());
    }, skip: !const bool.fromEnvironment('PREVIEW'));
  }
}
