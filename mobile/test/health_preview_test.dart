import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/app.dart';
import 'package:babybuddy_mobile/features/health/health_editor.dart';
import 'package:babybuddy_mobile/features/health/health_history.dart';
import 'package:babybuddy_mobile/features/health/health_kind.dart';
import 'package:babybuddy_mobile/features/health/health_store.dart';
import 'support/health_fakes.dart';
import 'support/navigation_fakes.dart';
import 'support/bath_fakes.dart';
import 'support/reminder_channel.dart';
import 'health_widget_test.dart' show healthApp;

void main() {
  mockReminderChannel();
  for (final dark in [false, true]) {
    testWidgets(
      'health screens ${dark ? 'dark' : 'light'}',
      (tester) async {
        await tester.runAsync(() async {
          for (final font in {
            'Roboto': 'Roboto-Regular.ttf',
            'MaterialIcons': 'MaterialIcons-Regular.otf',
          }.entries) {
            final loader = FontLoader(font.key);
            loader.addFont(
              File(
                '/sdks/flutter/bin/cache/artifacts/material_fonts/${font.value}',
              ).readAsBytes().then((data) => ByteData.sublistView(data)),
            );
            await loader.load();
          }
        });
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final api = HealthFakeApi();
        addTearDown(api.close);
        final care = NavigationCare(api);
        addTearDown(care.dispose);
        await care.initialize();
        await care.storage.write('reminder-permission-offered-v1', {
          'offered': true,
        });
        await tester.pumpWidget(
          RepaintBoundary(
            key: const Key('health-preview'),
            child: BabyBuddyApp(
              store: care,
              initialTheme: dark ? ThemeMode.dark : ThemeMode.light,
              initialLocale: const Locale('pt', 'BR'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('quick-incident')));
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(const Key('health-preview')),
          matchesGoldenFile(
            'previews/health-home-${dark ? 'dark' : 'light'}.png',
          ),
        );
        await tester.tap(find.text('Resumo').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Métricas').first);
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(const Key('health-preview')),
          matchesGoldenFile(
            'previews/health-metrics-${dark ? 'dark' : 'light'}.png',
          ),
        );
        await tester.pumpWidget(
          RepaintBoundary(
            key: const Key('health-preview'),
            child: healthApp(
              HealthEditor(
                store: HealthRecordStore(
                  api,
                  '7',
                  HealthKind.incident,
                  storage: BathMemoryStorage(),
                  clock: () => healthNow,
                ),
                childName: 'Criança de teste',
              ),
              dark: dark,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('health-situation-2')));
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(const Key('health-preview')),
          matchesGoldenFile(
            'previews/health-incident-${dark ? 'dark' : 'light'}.png',
          ),
        );
        await tester.pumpWidget(
          RepaintBoundary(
            key: const Key('health-preview'),
            child: healthApp(
              HealthHistoryScreen(
                store: HealthHistoryStore(api, '7', HealthKind.weight),
                childName: 'Criança de teste',
              ),
              dark: dark,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(const Key('health-preview')),
          matchesGoldenFile(
            'previews/health-evolution-${dark ? 'dark' : 'light'}.png',
          ),
        );
        await tester.pumpWidget(const SizedBox());
      },
      skip: !const bool.fromEnvironment('PREVIEW'),
    );
  }
}
