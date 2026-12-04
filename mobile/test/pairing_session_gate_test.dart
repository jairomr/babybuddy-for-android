import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/session/session_gate.dart';
import 'package:babybuddy_mobile/features/session/session_storage.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/reminder_channel.dart';

class FakePairStorage extends SessionStorage {
  final values = <String, Map<String, dynamic>>{};
  @override
  Future<Map<String, dynamic>?> read(String key) async => values[key];
  @override
  Future<void> write(String key, Map<String, dynamic> value) async {
    values[key] = value;
  }
}

class PairApi extends BabyBuddyApi {
  PairApi(super.address, {this.fail = false});
  final bool fail;
  String? paired;
  bool closed = false;
  @override
  Future<void> pair(String key, {String? ingressCookie}) async {
    if (fail) throw const ApiException(401);
    paired = key;
    username = 'paired-user';
  }

  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path == 'workspace/account/profile/') {
      return {
        'fields': [
          {'name': 'language', 'value': 'pt-br'},
        ],
      };
    }
    if (path == 'dashboard/') return {'children': []};
    throw const ApiException(404);
  }

  @override
  void close() {
    closed = true;
    super.close();
  }
}

void main() {
  mockReminderChannel();
  for (final fail in [false, true]) {
    testWidgets(
      'session gate pairs and persists only successful session: fail=$fail',
      (tester) async {
        final storage = FakePairStorage();
        PairApi? api;
        Locale? selectedLocale;
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SessionGate(
              theme: ThemeMode.light,
              onTheme: (_) {},
              onLocale: (value) => selectedLocale = value,
              storage: storage,
              apiFactory: (address) => api = PairApi(address, fail: fail),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Connect with QR or token'));
        await tester.tap(find.text('Connect with QR or token'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('pairing-address')),
          'https://example.test/',
        );
        await tester.enterText(
          find.byKey(const Key('pairing-token')),
          'a' * 40,
        );
        await tester.ensureVisible(find.text('Sign in').last);
        await tester.tap(find.text('Sign in').last);
        await tester.pumpAndSettle();
        if (fail) {
          expect(api!.closed, isTrue);
          expect(storage.values.containsKey('session'), isFalse);
          expect(find.byKey(const Key('pairing-token')), findsOneWidget);
        } else {
          expect(selectedLocale, const Locale('pt', 'BR'));
          expect(api!.paired, 'a' * 40);
          expect(
            storage.values['session']!['address'],
            'https://example.test/',
          );
          expect(storage.values['session']!.containsKey('key'), isFalse);
          expect(find.byKey(const Key('pairing-token')), findsNothing);
        }
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
