import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/home_widgets/widget_action.dart';

class WidgetApi extends BabyBuddyApi {
  WidgetApi() : super('https://example.test/') {
    username = 'parent';
  }
  bool authenticated = true;
  bool running = false;
  final writes = <Map<String, dynamic>>[];
  @override
  Future<bool> session() async => authenticated;
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, String>? form,
    Map<String, dynamic>? json,
  }) async {
    if (form != null) {
      writes.add({'path': path, ...form});
      return {'id': 7};
    }
    if (path == 'dashboard/') {
      return {
        'children': [
          {'id': 1, 'name': 'Child'},
        ],
      };
    }
    if (path.startsWith('workspace/resources/timers/')) {
      return {
        'rows': running
            ? [
                {'id': 7, 'active': true, 'name': 'feedings'},
              ]
            : [],
        'page_size': 20,
        'count': running ? 1 : 0,
      };
    }
    if (path.contains('/status/')) {
      return {
        'active': true,
        'can_convert': true,
        'start_at': '2026-12-01T10:00:00Z',
      };
    }
    if (path.startsWith('upcoming/')) {
      return {'server_now': '2026-12-01T10:00:00Z'};
    }
    if (path.startsWith('workspace/forms/changes/')) {
      return {
        'fields': [
          {'name': 'time', 'value': '2026-12-01T10:00:00Z', 'type': 'datetime'},
          {'name': 'rash_cream', 'value': false, 'type': 'checkbox'},
        ],
      };
    }
    throw StateError(path);
  }
}

void main() {
  Map<String, dynamic> target(WidgetApi api, String action) => {
    'scope': '${api.base}|parent',
    'child': '1',
    'operation': action,
  };
  test('stale account and removed child cannot write', () async {
    final api = WidgetApi();
    addTearDown(api.close);
    await expectLater(
      WidgetAction(api).execute({...target(api, 'start'), 'scope': 'other'}),
      throwsA(isA<ApiException>()),
    );
    await expectLater(
      WidgetAction(api).execute({...target(api, 'start'), 'child': '2'}),
      throwsA(isA<ApiException>()),
    );
    api.authenticated = false;
    await expectLater(
      WidgetAction(api).execute(target(api, 'start')),
      throwsA(isA<ApiException>()),
    );
    expect(api.writes, isEmpty);
  });
  test('start reconciles existing timer before creating', () async {
    final api = WidgetApi()..running = true;
    addTearDown(api.close);
    final result = await WidgetAction(api).execute(target(api, 'start'));
    expect(result['timerId'], 7);
    expect(api.writes, isEmpty);
    api.running = false;
    await WidgetAction(api).execute(target(api, 'start'));
    expect(api.writes, hasLength(1));
    expect(jsonDecode(api.writes.single['values'] as String)['child'], 1);
  });
  test(
    'diaper keeps server time and chosen fields; invalid input never writes',
    () async {
      final api = WidgetApi();
      addTearDown(api.close);
      final payload = {
        ...target(api, 'saveDiaper'),
        'wet': true,
        'solid': true,
        'color': 'yellow',
      };
      final result = await WidgetAction(
        api,
      ).execute({...payload, 'rashCream': true});
      expect(result['saved'], true);
      expect(
        (result['records'] as Map)['diaperLast'],
        DateTime.parse('2026-12-01T10:00:00Z').millisecondsSinceEpoch,
      );
      final value = jsonDecode(api.writes.single['values'] as String);
      expect(value['rash_cream'], true);
      expect(value['wet'], true);
      expect(value['solid'], true);
      expect(value['color'], 'yellow');
      expect(value['time'], '2026-12-01T10:00:00Z');
      await expectLater(
        WidgetAction(api).execute({...payload, 'color': 'invalid'}),
        throwsA(isA<ApiException>()),
      );
      expect(api.writes, hasLength(1));
    },
  );
}
