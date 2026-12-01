import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/theme.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/medications/dose_card.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'skip_dose_test.dart' show skipFixture, skipNow;

class SkipPreviewCare extends CareStore {
  SkipPreviewCare() : super(demo: false, clock: () => skipNow) {
    childId = '1';
  }
  @override
  Map<String, String> get childNames => {'1': 'Criança de teste'};
  @override
  bool get isDemo => false;
}

void main() {
  for (final dark in [false, true]) {
    testWidgets('skip dose preview $dark', (tester) async {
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
      tester.view.physicalSize = const Size(390, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final care = SkipPreviewCare();
      final dose = skipFixture();
      care.doses.add(dose);
      addTearDown(care.dispose);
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
              appBar: AppBar(title: const Text('Remédios')),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: ListenableBuilder(
                  listenable: care,
                  builder: (context, _) => DoseCard(dose: dose, store: care),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final state in ['pending', 'confirm', 'skipped']) {
        if (state == 'confirm') await tester.tap(find.text('Pular'));
        if (state == 'skipped') {
          await tester.tap(find.text('Confirmar que não foi dada'));
        }
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(const Key('preview')),
          matchesGoldenFile(
            'previews/skip-dose-$state-${dark ? 'dark' : 'light'}.png',
          ),
        );
      }
      await tester.pumpWidget(const SizedBox());
    }, skip: !const bool.fromEnvironment('PREVIEW'));
  }
}
