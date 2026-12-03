import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/session/app_pairing.dart';
import 'package:babybuddy_mobile/features/session/app_pairing_screen.dart';
import 'package:babybuddy_mobile/features/session/qr_scanner_screen.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';

Widget host(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('en'),
  home: child,
);
void main() {
  final key = 'a' * 40;
  final qr =
      'BABYBUDDY-LOGIN:${jsonEncode({
        'url': 'https://example.test/baby/',
        'api_key': key,
        'session_cookies': {'ingress_session': 'fixture'},
      })}';
  testWidgets(
    'scan fills fields, waits for explicit connect and preserves ingress',
    (tester) async {
      AppPairing? connected;
      final done = Completer<void>();
      await tester.pumpWidget(
        host(
          AppPairingScreen(
            onConnect: (value) async {
              connected = value;
              await done.future;
            },
            scan: (_) async => qr,
          ),
        ),
      );
      await tester.tap(find.text('Scan QR code'));
      await tester.pumpAndSettle();
      expect(connected, isNull);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('pairing-address')))
            .controller!
            .text,
        'https://example.test/baby/',
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('pairing-token')))
            .obscureText,
        isTrue,
      );
      await tester.ensureVisible(find.text('Sign in'));
      await tester.tap(find.text('Sign in'));
      await tester.pump();
      expect(connected!.key, key);
      expect(connected!.ingressCookie, 'fixture');
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      done.complete();
      await tester.pumpAndSettle();
    },
  );
  testWidgets(
    'cancel does not connect; invalid scans and network failures stay editable',
    (tester) async {
      var raw = null as String?;
      var attempts = 0;
      await tester.pumpWidget(
        host(
          AppPairingScreen(
            onConnect: (_) async {
              attempts++;
              throw const ApiException(401);
            },
            scan: (_) async => raw,
          ),
        ),
      );
      await tester.tap(find.text('Scan QR code'));
      await tester.pumpAndSettle();
      expect(attempts, 0);
      raw = 'not-a-login';
      await tester.tap(find.text('Scan QR code'));
      await tester.pumpAndSettle();
      expect(find.text('Invalid connection code or token.'), findsOneWidget);
      raw = qr;
      await tester.tap(find.text('Scan QR code'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Sign in'));
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(attempts, 1);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('pairing-token')))
            .controller!
            .text,
        key,
      );
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
    },
  );
  testWidgets(
    'editing server discards QR ingress cookie and manual token is validated',
    (tester) async {
      AppPairing? result;
      await tester.pumpWidget(
        host(
          AppPairingScreen(
            onConnect: (value) async {
              result = value;
            },
            scan: (_) async => qr,
          ),
        ),
      );
      await tester.tap(find.text('Scan QR code'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('pairing-address')),
        'https://different.test/',
      );
      await tester.enterText(find.byKey(const Key('pairing-token')), 'bad');
      await tester.ensureVisible(find.text('Sign in'));
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(result, isNull);
      await tester.enterText(find.byKey(const Key('pairing-token')), key);
      await tester.ensureVisible(find.text('Sign in'));
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(result!.address, 'https://different.test/');
      expect(result!.ingressCookie, isNull);
    },
  );
  testWidgets(
    'scanner returns first capture once and cancellation returns null',
    (tester) async {
      String? result;
      ValueChanged<String>? capture;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await Navigator.of(context).push<String>(
                  MaterialPageRoute(
                    builder: (_) => QrScannerScreen(
                      surface: (callback, error) {
                        capture = callback;
                        return Text(error);
                      },
                    ),
                  ),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Camera unavailable. Allow camera access or enter the token manually.',
        ),
        findsOneWidget,
      );
      capture!('first');
      capture!('duplicate');
      await tester.pumpAndSettle();
      expect(result, 'first');
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(result, isNull);
    },
  );
}
