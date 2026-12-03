import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/theme.dart';
import 'package:babybuddy_mobile/features/session/app_pairing_screen.dart';
import 'package:babybuddy_mobile/features/session/qr_scanner_screen.dart';
import 'package:babybuddy_mobile/features/session/session_gate.dart';
import 'package:babybuddy_mobile/features/session/session_storage.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/reminder_channel.dart';

class EmptyPairingStorage extends SessionStorage {
  @override
  Future<Map<String, dynamic>?> read(String key) async => null;
}

void main() {
  mockReminderChannel();
  const enabled = bool.fromEnvironment('PREVIEW');
  for (final brightness in Brightness.values) {
    testWidgets('pairing preview ${brightness.name}', (tester) async {
      await tester.runAsync(() async {
        for (final entry in {
          'Roboto': 'Roboto-Regular.ttf',
          'MaterialIcons': 'MaterialIcons-Regular.otf',
        }.entries) {
          final font = FontLoader(entry.key);
          font.addFont(
            File(
              '/sdks/flutter/bin/cache/artifacts/material_fonts/${entry.value}',
            ).readAsBytes().then((data) => ByteData.sublistView(data)),
          );
          await font.load();
        }
      });
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final screens = <String, Widget>{
        'login': SessionGate(
          theme: ThemeMode.system,
          onTheme: (_) {},
          onLocale: (_) {},
          storage: EmptyPairingStorage(),
        ),
        'pairing': AppPairingScreen(
          initialAddress: 'https://babybuddy.example.org/',
          onConnect: (_) async {},
        ),
        'camera-error': QrScannerScreen(
          surface: (callback, error) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(error, textAlign: TextAlign.center),
            ),
          ),
        ),
      };
      for (final entry in screens.entries) {
        await tester.pumpWidget(
          RepaintBoundary(
            key: ValueKey(entry.key),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: const Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: careTheme(brightness),
              home: entry.value,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(ValueKey(entry.key)),
          matchesGoldenFile('previews/qr-${entry.key}-${brightness.name}.png'),
        );
      }
    }, skip: !enabled);
  }
}
