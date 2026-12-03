import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/session/app_pairing.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/session/session_storage.dart';

class PairingStorage extends SessionStorage {
  final values = <String, Map<String, dynamic>>{};
  @override
  Future<Map<String, dynamic>?> read(String key) async => values[key];
  @override
  Future<void> write(String key, Map<String, dynamic> value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

void main() {
  const address = String.fromEnvironment('PAIRING_API_URL');
  test(
    'real QR connects Flutter, writes care, restores and obeys independent revocation',
    () async {
      final web = BabyBuddyApi(address);
      addTearDown(web.close);
      await web.login('qr-test', 'qr-test-only');
      final phone = await web.request(
        'connected-apps/',
        json: {'name': 'Android QR test'},
      );
      final tablet = await web.request(
        'connected-apps/',
        json: {'name': 'Second device'},
      );
      final qr = AppPairing.fromQr(phone['device'] as String);
      final mobile = BabyBuddyApi(qr.address);
      addTearDown(mobile.close);
      await mobile.pair(qr.key, ingressCookie: qr.ingressCookie);
      expect(mobile.username, 'qr-test');
      expect(jsonEncode(mobile.exportSession()).contains(qr.key), isFalse);
      final restored = BabyBuddyApi(qr.address)
        ..importSession(mobile.exportSession());
      addTearDown(restored.close);
      expect(await restored.session(), isTrue);
      final store = ApiCareStore(mobile, storage: PairingStorage());
      addTearDown(store.dispose);
      await store.initialize();
      store.draft(CareKind.diaper)
        ..wet = true
        ..notes = 'QR pairing synthetic care';
      await store.save(CareKind.diaper);
      expect(
        store.entries.any(
          (entry) => entry.notes == 'QR pairing synthetic care',
        ),
        isTrue,
      );
      await expectLater(
        mobile.request('connected-apps/', json: {'name': 'Not allowed'}),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 403)),
      );
      await web.request(
        'connected-apps/${phone['app']['id']}/revoke/',
        json: {},
      );
      await expectLater(
        mobile.request('dashboard/'),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 401)),
      );
      expect(await restored.session(), isFalse);
      final manual = BabyBuddyApi(address);
      addTearDown(manual.close);
      await manual.pair(tablet['key'] as String);
      expect(await manual.session(), isTrue);
      await manual.logout();
      expect(await manual.session(), isFalse);
    },
    skip: address.isEmpty,
  );
}
