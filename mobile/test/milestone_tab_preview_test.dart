import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/app.dart';
import 'milestone_test.dart' as fixtures;
import 'milestone_navigation_test.dart' show NavigationCare;

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'milestone tab red pending and achieved cards $dark',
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
        final api = fixtures.MilestoneApi();
        addTearDown(api.close);
        api.rows = [
          {
            ...fixtures.row(
              code: 'late',
              start: '2026-09-01',
              end: '2026-10-31',
              status: 'overdue',
            ),
            'text': 'Mantém a cabeça firme',
            'description': 'Observar durante as atividades do dia.',
            'source': 'Ministério da Saúde — Brasil',
          },
          {
            ...fixtures.row(
              code: 'done',
              achieved: '2026-11-25',
              status: 'achieved',
            ),
            'text': 'Sorri ao ouvir sua voz',
            'source': 'Ministério da Saúde — Brasil',
          },
        ];
        final care = NavigationCare(api);
        addTearDown(care.dispose);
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
        await tester.tap(find.byKey(const Key('milestones-tab')));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byKey(const Key('milestone-late')),
          180,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        final context = tester.element(find.byKey(const Key('milestone-late')));
        final card = tester.widget<Card>(
          find.byKey(const Key('milestone-late')),
        );
        expect(
          (card.shape! as RoundedRectangleBorder).side.color,
          Theme.of(context).colorScheme.error,
        );
        await expectLater(
          find.byKey(const Key('preview')),
          matchesGoldenFile(
            'previews/milestone-tab-pending-${dark ? 'dark' : 'light'}.png',
          ),
        );
        await tester.ensureVisible(
          find.byKey(const Key('milestones-achieved')),
        );
        await tester.tap(find.byKey(const Key('milestones-achieved')));
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(const Key('preview')),
          matchesGoldenFile(
            'previews/milestone-tab-achieved-${dark ? 'dark' : 'light'}.png',
          ),
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
      skip: !const bool.fromEnvironment('PREVIEW'),
    );
  }
}
