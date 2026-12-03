import 'support/test_care_store.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/theme.dart';
import 'package:babybuddy_mobile/core/care_icon.dart';
import 'package:babybuddy_mobile/features/care/care_editor.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/baths/bath_overview.dart';
import 'package:babybuddy_mobile/features/baths/bath_store.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/bath_fakes.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'bath button and last breast preview $dark',
      (tester) async {
        await tester.runAsync(() async {
          for (final e in {
            'Roboto': 'Roboto-Regular.ttf',
            'MaterialIcons': 'MaterialIcons-Regular.otf',
          }.entries) {
            final loader = FontLoader(e.key)
              ..addFont(
                File(
                  '/sdks/flutter/bin/cache/artifacts/material_fonts/${e.value}',
                ).readAsBytes().then(ByteData.sublistView),
              );
            await loader.load();
          }
        });
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        Widget app(Widget child) => RepaintBoundary(
          key: const Key('preview'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: careTheme(dark ? Brightness.dark : Brightness.light),
            home: Scaffold(body: child),
          ),
        );
        final care = TestCareStore();
        addTearDown(care.dispose);
        care.start(CareKind.feeding);
        care.draft(CareKind.feeding)
          ..food = Food.breastMilk
          ..method = FeedingMethod.both
          ..lastBreast = 'right';
        await tester.pumpWidget(
          app(CareEditor(store: care, kind: CareKind.feeding)),
        );
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          final context = tester.element(find.byType(CareEditor));
          for (final asset in [
            CareIcon.paths[CareKind.feeding]!,
            'assets/icons/breast_left.png',
            'assets/icons/breast_right.png',
          ]) {
            await precacheImage(AssetImage(asset), context);
          }
        });
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(const Key('preview')),
          matchesGoldenFile(
            'previews/last-breast-${dark ? 'dark' : 'light'}.png',
          ),
        );
        await tester.pumpWidget(const SizedBox());
        final api = BathFakeApi();
        addTearDown(api.close);
        await tester.pumpWidget(
          app(
            Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: BathOverview(
                  store: BathStore(
                    api,
                    '7',
                    storage: BathMemoryStorage(),
                    clock: () => bathNow,
                  ),
                  open: () async {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(const Key('open-bath')),
          matchesGoldenFile(
            'previews/bath-button-${dark ? 'dark' : 'light'}.png',
          ),
        );
        await tester.pumpWidget(const SizedBox());
      },
      skip: !const bool.fromEnvironment('PREVIEW'),
    );
  }
}
