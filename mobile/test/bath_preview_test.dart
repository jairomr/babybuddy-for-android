import 'package:babybuddy_mobile/app/app.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/theme.dart';
import 'package:babybuddy_mobile/core/care_icon.dart';
import 'package:babybuddy_mobile/features/baths/bath_screen.dart';
import 'package:babybuddy_mobile/features/baths/bath_store.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/bath_fakes.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets('bath preview $dark', (tester) async {
      await tester.runAsync(() async {
        for (final entry in {
          'Roboto': 'Roboto-Regular.ttf',
          'MaterialIcons': 'MaterialIcons-Regular.otf',
        }.entries) {
          final loader = FontLoader(entry.key);
          loader.addFont(
            File(
              '/sdks/flutter/bin/cache/artifacts/material_fonts/${entry.value}',
            ).readAsBytes().then(ByteData.sublistView),
          );
          await loader.load();
        }
      });
      tester.view.physicalSize = const Size(390, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = BathFakeApi();
      addTearDown(api.close);
      final store = BathStore(
        api,
        '7',
        storage: BathMemoryStorage(),
        clock: () => bathNow,
      );
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('bath-preview'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: careTheme(dark ? Brightness.dark : Brightness.light),
            home: BathScreen(store: store, childName: 'Criança de teste'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final context = tester.element(find.byType(BathScreen));
        for (final path in CareIcon.paths.values) {
          await precacheImage(AssetImage(path), context);
        }
      });
      store.update(text: "Banho tranquilo");
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('bath-preview')),
        matchesGoldenFile('previews/bath-${dark ? 'dark' : 'light'}.png'),
      );
      await tester.pumpWidget(const SizedBox());
      final care = CareStore(clock: () => bathNow);
      care.setDiaper(wet: true, rashCream: true);
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('diaper-preview'),
          child: BabyBuddyApp(
            store: care,
            initialLocale: const Locale('pt'),
            initialTheme: dark ? ThemeMode.dark : ThemeMode.light,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('rash-cream-true')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(
        find
            .ancestor(
              of: find.byKey(const Key('rash-cream-true')),
              matching: find.byType(Card),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('diaper-preview')),
        matchesGoldenFile(
          'previews/diaper-cream-${dark ? 'dark' : 'light'}.png',
        ),
      );
      await tester.pumpWidget(const SizedBox());
      care.dispose();
    }, skip: !const bool.fromEnvironment('PREVIEW'));
  }
}
