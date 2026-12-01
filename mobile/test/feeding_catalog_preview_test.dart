import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/theme.dart';
import 'package:babybuddy_mobile/features/care/care_editor.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/feeding/feeding_options.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'feeding_catalog_widget_test.dart' show CatalogStore;

void main() {
  for (final dark in [false, true]) {
    testWidgets('food catalog preview $dark', (tester) async {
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
      store.start(CareKind.feeding);
      store.draft(CareKind.feeding)
        ..food = Food.solidFood
        ..method = FeedingMethod.parentFed;
      store
          .draft(CareKind.feeding)
          .portions
          .add(FoodPortion('Maçã', amount: '30', unit: 'g', rating: 5));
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
              body: CareEditor(store: store, kind: CareKind.feeding),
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
        matchesGoldenFile('previews/food-${dark ? 'dark' : 'light'}.png'),
      );
      await tester.pumpWidget(const SizedBox());
    }, skip: !const bool.fromEnvironment('PREVIEW'));
  }
}
