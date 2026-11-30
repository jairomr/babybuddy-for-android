import 'dart:convert';
import 'dart:io';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';

void main() {
  test(
    'profile media resolves URLs, authenticates locally and refuses redirects',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final paths = <String>[];
      server.listen((request) async {
        paths.add(request.uri.path);
        expect(request.cookies.single.value, 'synthetic-session');
        if (request.uri.path.endsWith('missing')) {
          request.response.statusCode = 404;
        } else if (request.uri.path.endsWith('redirect')) {
          request.response.statusCode = 302;
          request.response.headers.set(
            'Location',
            'http://example.invalid/leak',
          );
        } else {
          request.response.add([1, 2, 3]);
        }
        await request.response.close();
      });
      final api = BabyBuddyApi('http://127.0.0.1:${server.port}/buddy/')
        ..importSession({
          'cookies': ['sessionid=synthetic-session; Path=/'],
        });
      addTearDown(api.close);
      expect(await api.picture('/media/child.png'), [1, 2, 3]);
      expect(await api.picture('media/child.png'), [1, 2, 3]);
      expect(await api.picture('/missing'), isNull);
      expect(await api.picture('/redirect'), isNull);
      expect(await api.picture('http://example.invalid/child.png'), isNull);
      expect(paths, [
        '/media/child.png',
        '/buddy/media/child.png',
        '/missing',
        '/redirect',
      ]);
    },
  );

  test('recognizes timers created by the legacy Android app', () {
    expect(timerKind('Amamentação-bbapp:1'), CareKind.feeding);
    expect(timerKind('Sono-bbapp:2'), CareKind.sleep);
    expect(timerKind('tummy time'), CareKind.tummyTime);
    expect(timerKind('pumping'), CareKind.pumping);
    expect(timerKind('unknown'), isNull);
  });
  test('server address preserves subpath and requires explicit HTTP', () {
    expect(
      BabyBuddyApi.normalizeAddress('example.org/buddy').toString(),
      'https://example.org/buddy/',
    );
    expect(
      BabyBuddyApi.normalizeAddress('http://localhost:8000/').toString(),
      'http://localhost:8000/',
    );
    for (final invalid in [
      'file:///tmp',
      'https://user:password@server',
      'https://host/?x=y',
    ]) {
      expect(
        () => BabyBuddyApi.normalizeAddress(invalid),
        throwsFormatException,
      );
    }
  });
  test('cookies, CSRF rotation and subpath; never follows redirects', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    var authenticated = false;
    final paths = <String>[];
    server.listen((request) async {
      paths.add(request.uri.path);
      request.response.headers.contentType = ContentType.json;
      if (request.uri.path.endsWith('session/login/')) {
        expect(request.headers.value('X-CSRFToken'), 'before');
        expect(request.cookies.any((c) => c.name == 'csrftoken'), isTrue);
        final body = jsonDecode(await utf8.decoder.bind(request).join());
        expect(body['username'], 'person');
        authenticated = true;
        request.response.cookies.add(
          Cookie('sessionid', 'session-fixture')..path = '/buddy/',
        );
        request.response.write('{}');
      } else if (request.uri.path.endsWith('session/')) {
        request.response.cookies.add(
          Cookie('csrftoken', authenticated ? 'rotated' : 'before')
            ..path = '/buddy/',
        );
        request.response.write(
          jsonEncode({
            'username': authenticated ? 'person' : null,
            'csrf_token': authenticated ? 'rotated' : 'before',
          }),
        );
      } else {
        expect(request.headers.value('X-CSRFToken'), 'rotated');
        expect(request.cookies.any((c) => c.name == 'sessionid'), isTrue);
        request.response.statusCode = 302;
        request.response.headers.set(
          'Location',
          'http://127.0.0.1:${server.port}/leak',
        );
      }
      await request.response.close();
    });
    final api = BabyBuddyApi('http://127.0.0.1:${server.port}/buddy');
    addTearDown(api.close);
    await api.login('person', 'test-only');
    await expectLater(
      api.request('save/', json: {}),
      throwsA(isA<ApiException>()),
    );
    expect(paths.every((p) => p.startsWith('/buddy/api/v2/')), isTrue);
    expect(paths.any((p) => p == '/leak'), isFalse);
    expect(api.exportSession().containsKey('password'), isFalse);
  });
}
