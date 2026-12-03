import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';

void main() {
  test(
    'pair bootstraps CSRF, keeps ingress, restores session and does not persist token',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final token = 'a' * 40;
      var authenticated = false;
      var revoked = false;
      server.listen((request) async {
        expect(request.uri.path.startsWith('/baby/api/v2/'), isTrue);
        expect(
          request.cookies.any(
            (c) => c.name == 'ingress_session' && c.value == 'fixture',
          ),
          isTrue,
        );
        request.response.headers.contentType = ContentType.json;
        if (request.uri.path.endsWith('connect/')) {
          expect(request.headers.value('X-CSRFToken'), 'csrf-test');
          expect(jsonDecode(await utf8.decoder.bind(request).join()), {
            'key': token,
          });
          authenticated = true;
          request.response.cookies.add(
            Cookie('sessionid', 'paired-session')..path = '/baby/',
          );
        }
        if (revoked) {
          request.response.statusCode = 401;
          request.response.write('{}');
        } else {
          request.response.write(
            jsonEncode({
              'csrf_token': 'csrf-test',
              'username': authenticated ? 'tester' : null,
            }),
          );
        }
        await request.response.close();
      });
      final address = 'http://127.0.0.1:${server.port}/baby/';
      final api = BabyBuddyApi(address);
      addTearDown(api.close);
      await api.pair(token, ingressCookie: 'fixture');
      expect(api.username, 'tester');
      final saved = api.exportSession();
      expect(jsonEncode(saved).contains(token), isFalse);
      final restored = BabyBuddyApi(address)..importSession(saved);
      addTearDown(restored.close);
      expect(await restored.session(), isTrue);
      revoked = true;
      await expectLater(
        restored.session(),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 401)),
      );
    },
  );
  test(
    'pair failure clears partial cookies and never follows redirects',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        if (request.uri.path.endsWith('connect/')) {
          request.response.statusCode = 302;
          request.response.headers.set('Location', 'https://other.test/');
        } else {
          request.response.headers.contentType = ContentType.json;
          request.response.cookies.add(Cookie('csrftoken', 'partial'));
          request.response.write(
            jsonEncode({'csrf_token': 'partial', 'username': null}),
          );
        }
        await request.response.close();
      });
      final api = BabyBuddyApi('http://127.0.0.1:${server.port}');
      addTearDown(api.close);
      await expectLater(
        api.pair('b' * 40),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 302)),
      );
      expect(api.exportSession()['cookies'], isEmpty);
      expect(api.csrf, isEmpty);
      expect(api.username, isNull);
    },
  );
}
