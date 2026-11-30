import 'support/reminder_channel.dart';
import 'dart:io';
import 'package:babybuddy_mobile/features/events/events_screen.dart';
import 'package:babybuddy_mobile/features/events/events_store.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';
import 'support/events_fakes.dart';
import 'package:babybuddy_mobile/features/countdowns/countdown_store.dart';
import 'package:babybuddy_mobile/features/countdowns/countdown_screen.dart';
import 'support/countdown_fakes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/app.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/core/care_icon.dart';
import 'package:babybuddy_mobile/features/session/session_gate.dart';
import 'package:babybuddy_mobile/features/session/session_storage.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'package:babybuddy_mobile/app/theme.dart';

class PreviewStorage extends SessionStorage {
  @override
  Future<Map<String, dynamic>?> read(String key) async => null;
}

void main() {
  mockReminderChannel();
  const enabled = bool.fromEnvironment('PREVIEW');
  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('render ${theme.name} interface', (tester) async {
      await tester.runAsync(() async {
        final fonts = FontLoader('Roboto');
        fonts.addFont(
          File(
            '/sdks/flutter/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
          ).readAsBytes().then((data) => ByteData.sublistView(data)),
        );
        await fonts.load();
        final icons = FontLoader('MaterialIcons');
        icons.addFont(
          File(
            '/sdks/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
          ).readAsBytes().then((data) => ByteData.sublistView(data)),
        );
        await icons.load();
      });
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('login-preview'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: careTheme(
              theme == ThemeMode.dark ? Brightness.dark : Brightness.light,
            ),
            home: SessionGate(
              theme: theme,
              onTheme: (_) {},
              onLocale: (_) {},
              storage: PreviewStorage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('login-preview')),
        matchesGoldenFile('previews/login-${theme.name}.png'),
      );
      final store = CareStore(clock: () => DateTime(2026, 11, 29, 12));
      addTearDown(store.dispose);
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('preview'),
          child: BabyBuddyApp(
            store: store,
            initialLocale: const Locale('pt'),
            initialTheme: theme,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final context = tester.element(find.byType(Scaffold).first);
        for (final path in [
          ...CareIcon.paths.values,
          'assets/icons/breast_left.png',
          'assets/icons/breast_right.png',
          'assets/legacy_icons/wet.png',
          'assets/legacy_icons/poop.png',
          'assets/legacy_icons/bottle.png',
          'assets/legacy_icons/solid_food.png',
        ]) {
          await precacheImage(AssetImage(path), context);
        }
      });
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('preview')),
        matchesGoldenFile('previews/home-${theme.name}.png'),
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('diaper-color-green')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('diaper-color-green')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('diaper-color-green')));
      store.setDiaper(wet: true, solid: true);
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('preview')),
        matchesGoldenFile('previews/diaper-${theme.name}.png'),
      );
      await tester.tap(find.text('Remédios').last);
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('preview')),
        matchesGoldenFile('previews/medications-${theme.name}.png'),
      );
      await tester.tap(find.text('Dei agora').first);
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('preview')),
        matchesGoldenFile('previews/confirmation-${theme.name}.png'),
      );
      await tester.tap(find.text('Hoje').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('timer-feeding')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('timer-feeding')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('timer-feeding')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leite materno'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('preview')),
        matchesGoldenFile('previews/feeding-${theme.name}.png'),
      );
      final countdownApi = CountdownFakeApi();
      addTearDown(countdownApi.close);
      final countdownStore = CountdownStore(
        countdownApi,
        childId: '7',
        childName: 'Bia (exemplo)',
        storage: CountdownMemoryStorage(),
        clock: () => countdownNow,
      );
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('countdown-preview'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: careTheme(
              theme == ThemeMode.dark ? Brightness.dark : Brightness.light,
            ),
            home: CountdownScreen(store: countdownStore, initialTab: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('countdown-preview')),
        matchesGoldenFile('previews/countdown-presets-${theme.name}.png'),
      );
      await tester.tap(find.byKey(const Key('start-countdown-1')));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('countdown-preview')),
        matchesGoldenFile('previews/countdown-running-${theme.name}.png'),
      );
      final eventsApi = EventsFakeApi();
      addTearDown(eventsApi.close);
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('events-preview'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: careTheme(
              theme == ThemeMode.dark ? Brightness.dark : Brightness.light,
            ),
            home: EventsScreen(
              store: EventsStore(eventsApi, '1'),
              reminders: ReminderService(eventsApi),
              childName: 'Bia (exemplo)',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('events-preview')),
        matchesGoldenFile('previews/events-${theme.name}.png'),
      );
      await tester.tap(find.text('Novo evento'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('events-preview')),
        matchesGoldenFile('previews/event-editor-${theme.name}.png'),
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }, skip: !enabled);
  }
}
