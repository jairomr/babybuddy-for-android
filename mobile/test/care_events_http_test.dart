import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';

void main() {
  final revision = 'a' * 64;
  test(
    'HTTP transport uses cookies, subpath and Last-Event-ID without redirects',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final api = BabyBuddyApi('http://127.0.0.1:${server.port}/family/');
      api.importSession({
        'cookies': ['sessionid=synthetic; Path=/family/'],
      });
      final seen = <HttpRequest>[];
      server.listen((request) async {
        seen.add(request);
        if (request.headers.value('Last-Event-ID') == null) {
          request.response.headers.contentType = ContentType(
            'text',
            'event-stream',
          );
          request.response.write('id: $revision\nevent: change\ndata: {}\n\n');
        } else {
          request.response.statusCode = 302;
          request.response.headers.set('Location', '/must-not-follow');
        }
        await request.response.close();
      });
      addTearDown(() async {
        api.close();
        await server.close(force: true);
      });
      expect((await api.careEvents(null).toList()).single.id, revision);
      expect(seen.single.uri.path, '/family/api/v2/care-events/');
      expect(seen.single.cookies.single.value, 'synthetic');
      await expectLater(
        api.careEvents(revision).toList(),
        throwsA(isA<ApiException>()),
      );
      expect(seen, hasLength(2));
      expect(seen.last.headers.value('Last-Event-ID'), revision);
    },
  );
}
