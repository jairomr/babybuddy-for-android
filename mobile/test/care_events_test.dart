import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/care_events.dart';

void main() {
  final revision = 'a' * 64;
  test(
    'parses split UTF8 CRLF frames, ignores heartbeats and unknown events',
    () async {
      final data = utf8.encode(
        ': conexão\r\n\r\nid: $revision\r\nevent: change\r\ndata: {"changed":true}\r\n\r\nevent: other\n\nid: $revision\nevent: ready\n\n',
      );
      final result = await decodeCareEvents(
        Stream.fromIterable(data.map((b) => [b])),
      ).toList();
      expect(result.map((e) => e.changed), [true, false]);
      expect(result.first.id, revision);
    },
  );
  test('bounds frames and rejects revoked authentication', () async {
    await expectLater(
      decodeCareEvents(Stream.value(utf8.encode('x' * 8193))).toList(),
      throwsFormatException,
    );
    await expectLater(
      decodeCareEvents(
        Stream.value(utf8.encode('event: auth-expired\ndata: {}\n\n')),
      ).toList(),
      throwsA(isA<CareSessionExpired>()),
    );
    expect(
      await decodeCareEvents(
        Stream.value(utf8.encode('id: invalid\nevent: change\n\n')),
      ).toList(),
      isEmpty,
    );
  });
  testWidgets('serializes reads, coalesces changes and retries failed reads', (
    tester,
  ) async {
    final events = StreamController<CareEvent>();
    var calls = 0;
    final first = Completer<void>();
    final watcher = CareEventWatcher(
      connect: (_) => events.stream,
      refresh: () async {
        calls++;
        if (calls == 1) await first.future;
        if (calls == 2) throw StateError('offline');
      },
      onExpired: () => fail('not expired'),
    );
    watcher.start();
    events.add(CareEvent(revision, true));
    events.add(CareEvent(revision, true));
    await tester.pump();
    expect(calls, 1);
    first.complete();
    await tester.pump();
    expect(calls, 2);
    await tester.pump(const Duration(seconds: 3));
    expect(calls, 3);
    events.add(CareEvent(revision, false));
    await tester.pump();
    expect(calls, 3);
    watcher.stop();
    unawaited(events.close());
    await tester.pump();
  });
  testWidgets('reconnects with cursor and stops on session expiration', (
    tester,
  ) async {
    final connections = <StreamController<CareEvent>>[];
    final cursors = <String?>[];
    var expired = false;
    final watcher = CareEventWatcher(
      connect: (id) {
        cursors.add(id);
        final stream = StreamController<CareEvent>();
        connections.add(stream);
        return stream.stream;
      },
      refresh: () async {},
      onExpired: () => expired = true,
    );
    watcher.start();
    connections.first.add(CareEvent(revision, true));
    await tester.pump();
    unawaited(connections.first.close());
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(cursors, [null, revision]);
    connections.last.addError(const CareSessionExpired());
    await tester.pump();
    expect(expired, true);
    unawaited(connections.last.close());
    await tester.pump();
    await tester.pump(const Duration(minutes: 1));
    expect(cursors, hasLength(2));
    watcher.stop();
  });
}
