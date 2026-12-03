import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/core/network/care_events.dart';
import 'package:babybuddy_mobile/features/home_widgets/widget_records.dart';

void main() {
  const address = String.fromEnvironment('SSE_API_URL');
  test(
    'SSE through proxy invalidates real widget history across sessions',
    () async {
      final reader = BabyBuddyApi(address);
      final writer = BabyBuddyApi(address);
      addTearDown(reader.close);
      addTearDown(writer.close);
      await reader.login('sse-fixture', 'sse-fixture-only');
      await writer.login('sse-fixture', 'sse-fixture-only');
      expect(reader.supportsCareEvents, true);
      final dashboard = await reader.request('dashboard/');
      final child = '${(dashboard['children'] as List).first['id']}';
      var events = StreamIterator<CareEvent>(reader.careEvents(null));
      addTearDown(() => events.cancel());
      expect(await events.moveNext().timeout(const Duration(seconds: 8)), true);
      final firstId = events.current.id;
      final now = DateTime.parse(
        (await writer.request(
              'upcoming/?child_id=$child&dose_days=1',
            ))['server_now']
            as String,
      );
      final time = now
          .subtract(const Duration(minutes: 20))
          .toUtc()
          .toIso8601String();
      final saved = await writer.request(
        'workspace/resources/changes/',
        form: {
          'values': jsonEncode({
            'child': int.parse(child),
            'time': time,
            'wet': true,
            'solid': false,
            'color': 'yellow',
            'notes': 'SSE synthetic',
          }),
        },
      );
      expect(await events.moveNext().timeout(const Duration(seconds: 8)), true);
      expect(events.current.changed, true);
      expect(events.current.id, isNot(firstId));
      final records = await widgetRecords(reader, child, now, {});
      expect(
        records['diaperLast'],
        DateTime.parse(time).millisecondsSinceEpoch,
      );
      final cursor = events.current.id;
      await events.cancel();
      events = StreamIterator(reader.careEvents(cursor));
      expect(await events.moveNext().timeout(const Duration(seconds: 8)), true);
      expect(events.current.changed, false);
      await writer.request(
        'workspace/resources/changes/${saved['id']}/delete/',
        json: {'confirmation': ''},
      );
      expect(await events.moveNext().timeout(const Duration(seconds: 8)), true);
      expect(events.current.changed, true);
      expect((await widgetRecords(reader, child, now, {}))['diaperLast'], null);
      await reader.logout();
      await expectLater(
        events.moveNext().timeout(const Duration(seconds: 8)),
        throwsA(isA<CareSessionExpired>()),
      );
    },
    skip: address.isEmpty,
  );
}
