import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/core/offline/offline_client.dart';
import 'package:babybuddy_mobile/core/offline/offline_database.dart';

class ReplayApi extends BabyBuddyApi {
  ReplayApi() : super('https://example.test') {
    userId = 42;
    username = 'caregiver';
  }
  bool loseResponse = false;
  int? failure;
  int saves = 0;
  final responses = <String, Map<String, dynamic>>{};
  final receipts = <String, Map<String, dynamic>>{};
  final received = <Map<String, dynamic>>[];
  @override
  Future<Map<String, dynamic>> requestDirect(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
    String? operationKey,
    String? baseRevision,
  }) async {
    if (failure != null) throw ApiException(failure!);
    if (path == 'session/') {
      return {'user_id': userId, 'username': username, 'csrf_token': 'csrf'};
    }
    if (form == null && json == null) {
      return responses[path] ?? {'children': []};
    }
    final result = receipts.putIfAbsent(operationKey!, () {
      saves++;
      received.add({'path': path, 'json': json, 'form': form});
      return {'id': saves, 'kind': path.split('/')[2]};
    });
    if (loseResponse) {
      loseResponse = false;
      throw const ApiException(0, uncertain: true);
    }
    return result;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late OfflineDatabase database;
  late ReplayApi api;
  late OfflineClient local;
  final now = DateTime.utc(2026, 12, 5, 12);
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('offline-test-');
    database = await OfflineDatabase.open(
      'server|42',
      path: '${directory.path}/care.sqlite',
    );
    api = ReplayApi();
    local = OfflineClient(api, database, clock: () => now)..disconnected = true;
    await local.initialize();
  });
  tearDown(() async {
    local.dispose();
    api.close();
    await database.close();
    await directory.delete(recursive: true);
  });

  test('pending diaper history uses cached localized rash choices', () async {
    await database.cache('workspace/history/?child_id=7&page=1', {
      'records': [],
      'count': 0,
      'page_size': 20,
    }, now);
    await database.cache('workspace/forms/changes/?child_id=7', {
      'fields': [
        {
          'name': 'rash_severity',
          'label': 'Assadura',
          'options': [
            {'value': 'moderate', 'label': 'Moderada'},
          ],
        },
      ],
    }, now);
    await local.write(
      'workspace/resources/changes/',
      form: {
        'values': jsonEncode({
          'child': 7,
          'time': now.toIso8601String(),
          'wet': true,
          'rash_severity': 'moderate',
        }),
      },
    );
    final history = await local.read('workspace/history/?child_id=7&page=1');
    expect(history['records'][0]['details'], [
      {'label': 'Assadura', 'value': 'Moderada'},
    ]);
    expect(history['records'][0]['_pending'], true);
  });
  test(
    'offline record survives reopen and delivery retains the original time',
    () async {
      await database.cache('workspace/history/?child_id=7&page=1', {
        'records': [],
        'count': 0,
        'page_size': 20,
      }, now);
      final response = await local.write(
        'workspace/resources/changes/',
        form: {
          'values': jsonEncode({
            'child': 7,
            'time': now.toIso8601String(),
            'wet': true,
          }),
        },
      );
      expect(response['_pending'], true);
      expect(api.saves, 0);
      final history = await local.read('workspace/history/?child_id=7&page=1');
      expect((history['records'] as List).single['_pending'], true);
      await database.close();
      database = await OfflineDatabase.open(
        'server|42',
        path: '${directory.path}/care.sqlite',
      );
      local.dispose();
      local = OfflineClient(
        api,
        database,
        clock: () => now.add(const Duration(hours: 3)),
      );
      await local.initialize();
      expect(local.pending, hasLength(1));
      await local.synchronize(probe: true);
      expect(api.saves, 1);
      expect(
        jsonDecode(
          (api.received.single['form'] as Map)['values'] as String,
        )['time'],
        now.toIso8601String(),
      );
      expect(local.pending, isEmpty);
    },
  );

  test(
    'lost response replays the same key and creates one server record',
    () async {
      local.disconnected = false;
      api.loseResponse = true;
      final result = await local.write(
        'workspace/resources/changes/',
        form: {
          'values': jsonEncode({
            'child': 7,
            'time': now.toIso8601String(),
            'wet': true,
          }),
        },
      );
      await local.synchronize();
      expect(result['_pending'], true);
      expect(api.saves, 1);
      await local.synchronize(probe: true);
      expect(api.saves, 1);
      expect(local.pending, isEmpty);
    },
  );

  test(
    'two consumers cannot claim a live lease and a dead lease is recoverable',
    () async {
      await database.enqueue('workspace/resources/changes/', {
        'form': {'values': '{}'},
      }, now);
      final first = await database.claim('first', now);
      expect(first, isNotNull);
      expect(await database.claim('second', now), isNull);
      final recovered = await database.claim(
        'second',
        now.add(const Duration(minutes: 16)),
      );
      expect(recovered?['id'], first?['id']);
      await database.finish(first!['id'] as int, 'first', result: {'id': 9});
      expect((await database.operations()).single['state'], 'sending');
      await database.finish(first['id'] as int, 'second', result: {'id': 9});
      expect(await database.operations(), isEmpty);
    },
  );

  test(
    'snapshots and pending records never cross account boundaries',
    () async {
      await database.cache('dashboard/', {
        'children': [
          {'id': 7},
        ],
      }, now);
      await database.enqueue('workspace/resources/changes/', {
        'form': {'values': '{}'},
      }, now);
      final other = OfflineDatabase(database.db, 'server|99');
      expect(await other.snapshot('dashboard/'), isNull);
      expect(await other.operations(), isEmpty);
    },
  );

  test(
    'unknown offline content is unavailable, not an empty history',
    () async {
      await expectLater(
        local.read('workspace/history/?child_id=99&page=1'),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 460)),
      );
    },
  );

  test(
    'rejected writes stay visible and are not retried automatically',
    () async {
      local.disconnected = false;
      api.failure = 422;
      final result = await local.write(
        'workspace/resources/changes/',
        form: {'values': '{}'},
      );
      expect(result['_pending'], true);
      await local.synchronize();
      expect(local.pending.single['state'], 'failed');
      api.failure = null;
      await local.synchronize(probe: true);
      expect(api.saves, 0);
      expect(local.pending, hasLength(1));
    },
  );

  test(
    'expired authentication does not fall back to cached permissions',
    () async {
      await database.cache('dashboard/', {'children': []}, now);
      local.disconnected = false;
      api.failure = 401;
      await expectLater(local.read('dashboard/'), throwsA(isA<ApiException>()));
      expect(local.authenticationRequired, true);
      await expectLater(
        local.write('workspace/resources/changes/', form: {'values': '{}'}),
        throwsA(isA<ApiException>()),
      );
      expect(await database.operations(), isEmpty);
    },
  );

  test('a local timer is consumed without displaying it again', () async {
    await database.cache('workspace/resources/timers/?child_id=7&page=1', {
      'rows': [],
      'count': 0,
      'page_size': 20,
    }, now);
    final timer = await local.write(
      'workspace/resources/timers/',
      form: {
        'values': jsonEncode({
          'child': 7,
          'name': 'feedings',
          'start': now.toIso8601String(),
        }),
      },
    );
    final status = await local.read('workspace/timers/${timer['id']}/status/');
    expect(status['active'], true);
    await local.write(
      'workspace/resources/feedings/',
      form: {
        'timer_id': '${timer['id']}',
        'values': jsonEncode({
          'child': 7,
          'start': now.toIso8601String(),
          'end': now.add(const Duration(minutes: 10)).toIso8601String(),
        }),
      },
    );
    final timers = await local.read(
      'workspace/resources/timers/?child_id=7&page=1',
    );
    expect(timers['rows'], isEmpty);
    await local.synchronize(probe: true);
    expect(api.received, hasLength(2));
    expect((api.received.last['form'] as Map)['timer_id'], '1');
  });
  test(
    'one stable intent persists once even with concurrent enqueue calls',
    () async {
      final key = operationKey();
      await Future.wait(
        List.generate(
          8,
          (_) => database.enqueue(
            'workspace/resources/changes/',
            {
              'form': {'values': '{}'},
            },
            now,
            key: key,
          ),
        ),
      );
      expect(await database.operations(), hasLength(1));
    },
  );

  test(
    'rejected edit uses a new key and preserves unrelated remote changes',
    () async {
      const path = 'workspace/resources/changes/9/';
      final original = {
        'fields': [
          {'name': 'notes', 'value': 'original'},
          {'name': 'wet', 'value': true},
        ],
        'revision': 'a',
      };
      await database.cache(path, original, now);
      await local.write(
        path,
        form: {
          'values': jsonEncode({'notes': 'my edit', 'wet': true}),
        },
      );
      final first = (await database.operations()).single;
      local.disconnected = false;
      api.failure = 409;
      await local.synchronize();
      expect(local.pending.single['state'], 'conflict');
      api.failure = null;
      api.responses[path] = {
        'fields': [
          {'name': 'notes', 'value': 'other caregiver'},
          {'name': 'wet', 'value': false},
        ],
        'revision': 'b',
      };
      final form = await local.pendingForm(first['id'] as int);
      expect(form['_offline_conflict'], true);
      expect(form['fields'][0]['_offline_server_value'], 'other caregiver');
      await expectLater(
        local.reviseRejected(first['id'] as int, {
          'notes': 'my edit',
          'wet': true,
        }, expectedRevision: 'a'),
        throwsA(isA<ApiException>()),
      );
      local.disconnected = true;
      await local.reviseRejected(first['id'] as int, {
        'notes': 'my edit',
        'wet': true,
      }, expectedRevision: 'b');
      final corrected = local.pending.single;
      expect(corrected['operation_key'], isNot(first['operation_key']));
      final values = jsonDecode(
        corrected['payload']['form']['values'] as String,
      );
      expect(values, {'notes': 'my edit', 'wet': false});
    },
  );

  test(
    'downloaded files remain available only to their account after reopen',
    () async {
      final source = File('${directory.path}/source.txt');
      await source.writeAsString('private note');
      await local.cacheFile('/notes/1/attachment/', source);
      await source.delete();
      expect(
        await (await local.cachedFile('/notes/1/attachment/'))!.readAsString(),
        'private note',
      );
      final other = OfflineClient(
        api,
        OfflineDatabase(database.db, 'other|42'),
      );
      expect(await other.cachedFile('/notes/1/attachment/'), isNull);
      other.dispose();
      local.authenticationRequired = true;
      await expectLater(
        local.cachedFile('/notes/1/attachment/'),
        throwsA(isA<ApiException>()),
      );
    },
  );

  test(
    'queued attachment owns a durable copy and validates size before enqueue',
    () async {
      final source = File('${directory.path}/draft.txt');
      await source.writeAsString('care');
      await local.write(
        'workspace/resources/notes/',
        fields: {
          'values': [
            jsonEncode({'child': 7, 'note': 'attachment'}),
          ],
        },
        files: [ApiUpload(path: source.path, name: 'note.txt', size: 4)],
      );
      await source.delete();
      final saved = local.pending.single['payload']['files'][0];
      expect(await File(saved['path'] as String).readAsString(), 'care');
      await expectLater(
        local.write(
          'workspace/resources/notes/',
          fields: {
            'values': ['{}'],
          },
          files: [ApiUpload(path: 'missing', name: 'large', size: 10000001)],
        ),
        throwsA(isA<ApiException>()),
      );
      expect(await database.operations(), hasLength(1));
    },
  );

  test(
    'countdown start and cancellation retain original local times',
    () async {
      const path = 'countdowns/?child_id=7&status=running&page=1';
      await database.cache(path, {
        'presets': [
          {'id': 3, 'minutes': 5, 'reason': 'Care'},
        ],
        'items': [],
        'total': 0,
      }, now);
      final started = await local.write(
        'countdowns/start/',
        json: {
          'child_id': 7,
          'preset_id': 3,
          'started_at': now.toIso8601String(),
        },
      );
      expect(
        DateTime.parse(started['due_at'] as String),
        now.add(const Duration(minutes: 5)),
      );
      await local.write(
        'countdowns/${started['id']}/cancel/',
        json: {
          'version': 1,
          'cancelled_at': now.add(const Duration(minutes: 2)).toIso8601String(),
        },
      );
      expect((await local.read(path))['items'], isEmpty);
    },
  );

  test('pending events appear in their cached calendar day', () async {
    const path = 'calendar/?year=2026&month=12&child_id=7';
    await database.cache(path, {
      'days': [
        {'date': '2026-12-05', 'events': [], 'doses': []},
        {'date': '2026-12-06', 'events': [], 'doses': []},
      ],
    }, now);
    await local.write(
      'workspace/resources/events/',
      form: {
        'values': jsonEncode({
          'child': 7,
          'title': 'Appointment',
          'start': now.toIso8601String(),
          'end': now.add(const Duration(hours: 1)).toIso8601String(),
        }),
      },
    );
    final calendar = await local.read(path);
    expect(calendar['days'][0]['events'], hasLength(1));
    expect(calendar['days'][0]['events'][0]['_pending'], true);
    expect(calendar['days'][1]['events'], isEmpty);
  });
  test(
    'a confirmed write stays visible if the next delivery loses connection',
    () async {
      const path = 'workspace/history/?child_id=7&page=1';
      await database.cache(path, {
        'records': [],
        'count': 0,
        'page_size': 20,
      }, now);
      await local.write(
        'workspace/resources/changes/',
        form: {
          'values': jsonEncode({
            'child': 7,
            'time': now.toIso8601String(),
            'notes': 'delivered',
          }),
        },
      );
      final claimed = await database.claim('test', now);
      await database.finish(claimed!['id'] as int, 'test', result: {'id': 100});
      await local.write(
        'workspace/resources/changes/',
        form: {
          'values': jsonEncode({
            'child': 7,
            'time': now.toIso8601String(),
            'notes': 'waiting',
          }),
        },
      );
      final history = await local.read(path);
      final records = history['records'] as List;
      expect(records, hasLength(2));
      expect(
        records.where((r) => r['notes'] == 'delivered').single['_pending'],
        false,
      );
      expect(
        records.where((r) => r['notes'] == 'waiting').single['_pending'],
        true,
      );
    },
  );

  test(
    'an unavailable dependent operation does not block independent care',
    () async {
      await local.write(
        'workspace/resources/feedings/',
        form: {
          'timer_id': '-999',
          'values': jsonEncode({'child': 7}),
        },
      );
      await local.write(
        'workspace/resources/changes/',
        form: {
          'values': jsonEncode({'child': 7}),
        },
      );
      await local.synchronize(probe: true);
      expect(api.received, hasLength(1));
      expect(api.received.single['path'], 'workspace/resources/changes/');
      expect(local.pending, hasLength(1));
    },
  );

  test('schema upgrade retains a pending operation and its identity', () async {
    final row = await database.enqueue('workspace/resources/changes/', {
      'form': {'values': '{}'},
    }, now);
    await database.db.execute(
      'ALTER TABLE operations DROP COLUMN confirmed_at',
    );
    await database.db.execute('PRAGMA user_version=1');
    await database.close();
    local.dispose();
    database = await OfflineDatabase.open(
      'server|42',
      path: '${directory.path}/care.sqlite',
    );
    local = OfflineClient(api, database)..disconnected = true;
    await local.initialize();
    expect(local.pending.single['operation_key'], row['operation_key']);
    final claimed = await database.claim('migrated', now);
    await database.finish(claimed!['id'] as int, 'migrated', result: {'id': 1});
    expect(
      (await database.findOperation(
        row['operation_key'] as String,
      ))!['confirmed_at'],
      isNotNull,
    );
  });

  test('separate SQLite connections share one delivery lease', () async {
    await database.enqueue('workspace/resources/changes/', {
      'form': {'values': '{}'},
    }, now);
    final widgetDatabase = await OfflineDatabase.open(
      'server|42',
      path: '${directory.path}/care.sqlite',
    );
    try {
      final claimed = await Future.wait([
        database.claim('app', now),
        widgetDatabase.claim('widget', now),
      ]);
      expect(claimed.whereType<Map>(), hasLength(1));
    } finally {
      await widgetDatabase.close();
    }
  });

  test(
    'discard checks actual dependencies instead of dates containing the same digits',
    () async {
      final first = await database.enqueue('workspace/resources/changes/', {
        'form': {
          'values': jsonEncode({'time': now.toIso8601String()}),
        },
      }, now);
      await database.enqueue('workspace/resources/changes/', {
        'form': {
          'values': jsonEncode({'time': now.toIso8601String()}),
        },
      }, now);
      await database.db.update(
        'operations',
        {'state': 'failed'},
        where: 'id=?',
        whereArgs: [first['id']],
      );
      await local.dismissRejected(first['id'] as int);
      expect(local.pending, hasLength(1));
      final timer = await database.enqueue('workspace/resources/timers/', {
        'form': {'values': '{}'},
      }, now);
      await database.db.update(
        'operations',
        {'state': 'failed'},
        where: 'id=?',
        whereArgs: [timer['id']],
      );
      await database.enqueue('workspace/resources/feedings/', {
        'form': {'values': '{}', 'timer_id': '-${timer['id']}'},
      }, now);
      await expectLater(
        local.dismissRejected(timer['id'] as int),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 409)),
      );
    },
  );
}
