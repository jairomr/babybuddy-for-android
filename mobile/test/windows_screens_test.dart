import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/app.dart';
import 'package:babybuddy_mobile/app/theme.dart';
import 'package:babybuddy_mobile/core/care_icon.dart';
import 'package:babybuddy_mobile/features/baths/bath_screen.dart';
import 'package:babybuddy_mobile/features/baths/bath_store.dart';
import 'package:babybuddy_mobile/features/countdowns/countdown_screen.dart';
import 'package:babybuddy_mobile/features/countdowns/countdown_store.dart';
import 'package:babybuddy_mobile/features/events/events_screen.dart';
import 'package:babybuddy_mobile/features/events/events_store.dart';
import 'package:babybuddy_mobile/features/notes/notes_screen.dart';
import 'package:babybuddy_mobile/features/notes/notes_store.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';
import 'package:babybuddy_mobile/features/health/health_editor.dart';
import 'package:babybuddy_mobile/features/health/health_kind.dart';
import 'package:babybuddy_mobile/features/health/health_store.dart';
import 'package:babybuddy_mobile/features/session/app_pairing_screen.dart';
import 'package:babybuddy_mobile/features/session/session_gate.dart';
import 'package:babybuddy_mobile/features/session/session_storage.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/bath_fakes.dart';
import 'support/countdown_fakes.dart';
import 'support/events_fakes.dart';
import 'support/health_fakes.dart';
import 'support/navigation_fakes.dart';
import 'support/notes_fakes.dart';
import 'support/reminder_channel.dart';
import 'support/test_care_store.dart';

class WindowsPreviewStorage extends SessionStorage {
  @override
  Future<Map<String, dynamic>?> read(String key) async => null;
}

void main() {
  mockReminderChannel();
  const enabled = bool.fromEnvironment('WINDOWS_PREVIEW');
  for (final dark in [false, true]) {
    for (final compact in [false, true]) {
      testWidgets(
        'Windows screens dark=$dark compact=$compact',
        (tester) async {
          expect(
            Platform.isWindows,
            isTrue,
            reason: 'Run on a Windows runner.',
          );
          expect(defaultTargetPlatform, TargetPlatform.windows);
          tester.view.physicalSize = compact
              ? const Size(960, 720)
              : const Size(1366, 768);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = compact
              ? 1.25
              : 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.runAsync(() async {
            final root = Platform.environment['FLUTTER_ROOT'];
            expect(root, isNotNull);
            final windows = Platform.environment['WINDIR'];
            expect(windows, isNotNull);
            final segoe = FontLoader('Segoe UI');
            for (final name in [
              'segoeui.ttf',
              'segoeuib.ttf',
              'segoeuil.ttf',
            ]) {
              segoe.addFont(
                File(
                  '$windows/Fonts/$name',
                ).readAsBytes().then((data) => ByteData.sublistView(data)),
              );
            }
            await segoe.load();
            for (final font in {
              'Roboto': 'Roboto-Regular.ttf',
              'MaterialIcons': 'MaterialIcons-Regular.otf',
            }.entries) {
              final loader = FontLoader(font.key);
              loader.addFont(
                File(
                  '$root/bin/cache/artifacts/material_fonts/${font.value}',
                ).readAsBytes().then((data) => ByteData.sublistView(data)),
              );
              await loader.load();
            }
          });
          final mode = dark ? ThemeMode.dark : ThemeMode.light;
          final suffix =
              '${dark ? 'dark' : 'light'}-${compact ? 'compact' : 'wide'}';
          Widget app(Widget home) => MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('pt', 'BR'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: careTheme(dark ? Brightness.dark : Brightness.light),
            home: home,
          );
          Future<void> mount(Widget widget) async {
            await tester.pumpWidget(const SizedBox());
            await tester.pumpWidget(
              RepaintBoundary(key: const Key('windows-root'), child: widget),
            );
            await tester.pumpAndSettle();
          }

          Future<void> capture(String name) async {
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: name);
            await expectLater(
              find.byKey(const Key('windows-root')),
              matchesGoldenFile('windows_previews/$name-$suffix.png'),
            );
          }

          await mount(
            app(
              SessionGate(
                theme: mode,
                onTheme: (_) {},
                onLocale: (_) {},
                storage: WindowsPreviewStorage(),
              ),
            ),
          );
          await capture('login');
          await tester.tap(find.text('Conectar com QR ou token'));
          await tester.pumpAndSettle();
          expect(find.byType(AppPairingScreen), findsOneWidget);
          expect(find.text('Ler QR code'), findsNothing);
          await capture('token-connection');
          await tester.tap(find.text('Entrar').last);
          await capture('token-validation');

          final api = HealthFakeApi();
          addTearDown(api.close);
          final care = NavigationCare(api);
          addTearDown(care.dispose);
          await care.initialize();
          await mount(
            BabyBuddyApp(
              store: care,
              initialLocale: const Locale('pt', 'BR'),
              initialTheme: mode,
            ),
          );
          await tester.runAsync(() async {
            final context = tester.element(find.byType(Scaffold).first);
            for (final path in CareIcon.paths.values.toSet()) {
              await precacheImage(AssetImage(path), context);
            }
          });
          expect(find.byType(NavigationRail), findsOneWidget);
          await capture('home');
          await tester.tap(find.byTooltip('Aparência e sobre'));
          await capture('settings');
          expect(find.text('Widgets da tela inicial'), findsNothing);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          for (final entry in {
            'medications': 'Remédios',
            'milestones': 'Marcos',
            'activities': 'Atividades',
            'summary': 'Resumo',
          }.entries) {
            await tester.tap(
              find.descendant(
                of: find.byType(NavigationRail),
                matching: find.text(entry.value),
              ),
            );
            await capture(entry.key);
          }
          await tester.tap(find.text('Métricas').first);
          await capture('metrics');

          for (final kind in HealthKind.values) {
            await mount(
              app(
                HealthEditor(
                  store: HealthRecordStore(
                    api,
                    '7',
                    kind,
                    storage: BathMemoryStorage(),
                    clock: () => healthNow,
                  ),
                  childName: 'Criança de teste',
                ),
              ),
            );
            await capture('editor-${kind.name}');
          }

          final bathApi = BathFakeApi();
          addTearDown(bathApi.close);
          await mount(
            app(
              BathScreen(
                store: BathStore(
                  bathApi,
                  '7',
                  storage: BathMemoryStorage(),
                  clock: () => bathNow,
                ),
                childName: 'Criança de teste',
              ),
            ),
          );
          await capture('bath');
          final notesApi = NotesFakeApi();
          addTearDown(notesApi.close);
          await mount(
            app(
              NotesScreen(
                store: NotesStore(
                  notesApi,
                  '7',
                  storage: NotesMemoryStorage(),
                  files: FakeNoteFiles(),
                  clock: () => healthNow,
                ),
                childName: 'Criança de teste',
              ),
            ),
          );
          await capture('notes');
          final countdownApi = CountdownFakeApi();
          addTearDown(countdownApi.close);
          await mount(
            app(
              CountdownScreen(
                store: CountdownStore(
                  countdownApi,
                  childId: '7',
                  childName: 'Criança de teste',
                  storage: CountdownMemoryStorage(),
                  clock: () => countdownNow,
                ),
                initialTab: 1,
              ),
            ),
          );
          await capture('countdown-presets');
          final eventsApi = EventsFakeApi();
          addTearDown(eventsApi.close);
          await mount(
            app(
              EventsScreen(
                store: EventsStore(eventsApi, '7'),
                reminders: ReminderService(
                  eventsApi,
                  storage: CountdownMemoryStorage(),
                ),
                childName: 'Criança de teste',
              ),
            ),
          );
          await capture('calendar');
          await tester.tap(find.text('Novo evento'));
          await capture('event-editor');
          final doseCare = TestCareStore(clock: () => healthNow);
          addTearDown(doseCare.dispose);
          await mount(
            BabyBuddyApp(
              store: doseCare,
              initialLocale: const Locale('pt', 'BR'),
              initialTheme: mode,
            ),
          );
          await tester.tap(
            find.descendant(
              of: find.byType(NavigationRail),
              matching: find.text('Remédios'),
            ),
          );
          await capture('medications-populated');
          await tester.tap(find.text('Dei agora').first);
          await capture('medication-confirmation');
          await tester.pumpWidget(const SizedBox());
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
        skip: !enabled,
        variant: TargetPlatformVariant.only(TargetPlatform.windows),
      );
    }
  }
}
