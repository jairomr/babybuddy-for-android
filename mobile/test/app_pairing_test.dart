import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/session/app_pairing.dart';

void main() {
  final key = 'a' * 40;
  String code(Map<String, Object?> values) =>
      'BABYBUDDY-LOGIN:${jsonEncode(values)}';
  test(
    'parses server, subpath and only ingress cookie without side effects',
    () {
      final parsed = AppPairing.fromQr(
        code({
          'url': 'https://example.test/baby/',
          'api_key': key,
          'session_cookies': {
            'ingress_session': 'ingress-test',
            'sessionid': 'never-import',
            'csrftoken': 'never-import',
          },
        }),
      );
      expect(parsed.address, 'https://example.test/baby/');
      expect(parsed.key, key);
      expect(parsed.ingressCookie, 'ingress-test');
      expect(
        AppPairing.fromQr(
          code({'url': 'http://localhost:8000', 'api_key': key}),
        ).ingressCookie,
        isNull,
      );
      expect(
        AppPairing.manual('example.test/baby', ' $key ').address,
        'https://example.test/baby/',
      );
    },
  );
  test('rejects untrusted payloads without including secrets in errors', () {
    for (final raw in [
      '',
      'x' * 17000,
      'https://example.test',
      'BABYBUDDY-LOGIN:{',
      'BABYBUDDY-LOGIN:[]',
      code({'url': 1, 'api_key': key}),
      code({'url': 'https://example.test', 'api_key': null}),
      code({'url': 'https://example.test', 'api_key': 'short'}),
      code({'url': 'file:///tmp', 'api_key': key}),
      code({'url': 'https://user:secret@example.test/', 'api_key': key}),
      code({'url': 'https://example.test/?token=secret', 'api_key': key}),
      code({'url': 'https://example.test/#secret', 'api_key': key}),
      code({
        'url': 'https://example.test/',
        'api_key': key,
        'session_cookies': [],
      }),
      ...['', 4, 'bad\r\nCookie: secret', 'bad; cookie'].map(
        (value) => code({
          'url': 'https://example.test/',
          'api_key': key,
          'session_cookies': {'ingress_session': value},
        }),
      ),
    ]) {
      expect(() => AppPairing.fromQr(raw), throwsA(isA<InvalidPairingCode>()));
    }
  });
}
