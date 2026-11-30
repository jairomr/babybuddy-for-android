import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';

void main() {
  test(
    'multipart streams files with known size, repeated removals, session and CSRF',
    () async {
      final directory = await Directory.systemTemp.createTemp('notes-http');
      addTearDown(() => directory.delete(recursive: true));
      final file = await File(
        '${directory.path}/fixture',
      ).writeAsBytes([0, 1, 2, 255]);
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      var requests = 0;
      server.listen((req) async {
        requests++;
        expect(req.uri.path, '/buddy/api/v2/workspace/resources/notes/');
        expect(req.headers.value('X-CSRFToken'), 'synthetic-csrf');
        expect(req.cookies.single.value, 'synthetic-session');
        expect(req.headers.contentType!.mimeType, 'multipart/form-data');
        final bytes = await req.fold<List<int>>(
          [],
          (data, chunk) => data..addAll(chunk),
        );
        expect(bytes.length, req.contentLength);
        final body = latin1.decode(bytes);
        expect(RegExp('name="remove_attachments"').allMatches(body).length, 2);
        expect(body, contains('name="attachments"; filename="report.pdf"'));
        expect(body, contains('"note":"Fixture"'));
        req.response.headers.contentType = ContentType.json;
        req.response.write('{"id":1,"kind":"notes"}');
        await req.response.close();
      });
      final api = BabyBuddyApi('http://127.0.0.1:${server.port}/buddy/')
        ..csrf = 'synthetic-csrf'
        ..importSession({
          'cookies': ['sessionid=synthetic-session; Path=/'],
        });
      addTearDown(api.close);
      final result = await api.multipart(
        'workspace/resources/notes/',
        fields: {
          'values': [
            jsonEncode({'note': 'Fixture'}),
          ],
          'remove_attachments': ['1', '2'],
        },
        files: [ApiUpload(path: file.path, name: 'report.pdf', size: 4)],
      );
      expect(result['id'], 1);
      expect(requests, 1);
      await expectLater(
        api.multipart(
          'workspace/resources/notes/',
          fields: {},
          files: [ApiUpload(path: file.path, name: 'x', size: 10)],
        ),
        throwsA(isA<ApiException>()),
      );
      expect(requests, 1);
    },
  );
  test(
    'private download authenticates locally and refuses redirects and other origins',
    () async {
      final directory = await Directory.systemTemp.createTemp('notes-download');
      addTearDown(() => directory.delete(recursive: true));
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      var requests = 0;
      server.listen((req) async {
        requests++;
        expect(req.cookies.single.value, 'fixture');
        if (req.uri.path == '/redirect') {
          req.response.statusCode = 302;
          req.response.headers.set(
            'Location',
            'https://example.invalid/private',
          );
        } else {
          req.response.add([1, 2, 3]);
        }
        await req.response.close();
      });
      final api = BabyBuddyApi('http://127.0.0.1:${server.port}')
        ..importSession({
          'cookies': ['sessionid=fixture; Path=/'],
        });
      addTearDown(api.close);
      final path = '${directory.path}/attachment';
      await api.downloadAttachment('/private', path);
      expect(await File(path).readAsBytes(), [1, 2, 3]);
      await expectLater(
        api.downloadAttachment('/redirect', path),
        throwsA(isA<ApiException>()),
      );
      expect(await File(path).exists(), false);
      await expectLater(
        api.downloadAttachment('https://example.invalid/private', path),
        throwsA(isA<ApiException>()),
      );
      expect(requests, 2);
    },
  );
}
