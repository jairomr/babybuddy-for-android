import 'dart:convert';
import 'offline_database.dart';

class UnresolvedLocalReference implements Exception {}

bool hasLocalReference(String path) =>
    RegExp(r'/-\d+/|timer_id=-\d+').hasMatch(path);

bool supportsOfflineWrite(String path) =>
    RegExp(
      r'^workspace/resources/(feedings|sleep|tummy-times|pumping|changes|notes|medication|baths|timers|events|children|weight|height|head-circumference|bmi|temperature|incidents|treatments)/',
    ).hasMatch(path) ||
    RegExp(
      r'^treatments/\d+/(confirm|skip|record|activation)/$',
    ).hasMatch(path) ||
    path == 'milestones/observation/' ||
    path.startsWith('countdowns/') ||
    path.startsWith('countdown-presets/') ||
    path == 'custom-activities/start/' ||
    RegExp(r'^custom-activities/entries/-?\d+/finish/$').hasMatch(path) ||
    RegExp(r'^children/\d+/diaper-inventory/(profile|stock)/$').hasMatch(path);

Map<String, dynamic> operationValues(Map operation) {
  final payload = operation['payload'] as Map;
  if (payload['json'] is Map) {
    return Map<String, dynamic>.from(payload['json'] as Map);
  }
  final form = payload['form'] as Map?;
  final fields = payload['fields'] as Map?;
  final raw = form?['values'] ?? (fields?['values'] as List?)?.firstOrNull;
  return raw is String ? Map<String, dynamic>.from(jsonDecode(raw) as Map) : {};
}

Future<int> _remoteId(int id, OfflineDatabase db) async {
  if (id >= 0) return id;
  final result = await db.resultFor(id);
  final remote = result?['id'];
  if (remote is! int) throw UnresolvedLocalReference();
  return remote;
}

Future<String> resolveLocalPath(String path, OfflineDatabase db) async {
  for (final match in RegExp(r'/-\d+/').allMatches(path).toList()) {
    final id = int.parse(match[0]!.replaceAll('/', ''));
    path = path.replaceAll('/$id/', '/${await _remoteId(id, db)}/');
  }
  return path;
}

Future<Map<String, dynamic>> resolveLocalPayload(
  Map<String, dynamic> payload,
  OfflineDatabase db,
) async {
  Future<Map<String, dynamic>> values(Map data) async {
    final next = Map<String, dynamic>.from(data);
    for (final key in [
      'id',
      'timer_id',
      'preset_id',
      'revision_id',
      'child_id',
      'child',
    ]) {
      final value = next[key];
      final id = value is int ? value : int.tryParse('$value');
      if (id != null && id < 0) {
        final remote = await _remoteId(id, db);
        next[key] = value is String ? '$remote' : remote;
      }
    }
    return next;
  }

  final next = Map<String, dynamic>.from(payload);
  if (next['json'] is Map) next['json'] = await values(next['json'] as Map);
  if (next['form'] is Map) {
    final form = await values(next['form'] as Map);
    if (form['values'] is String) {
      form['values'] = jsonEncode(
        await values(jsonDecode(form['values'] as String) as Map),
      );
    }
    next['form'] = form;
  }
  if (next['fields'] is Map) {
    final fields = Map<String, dynamic>.from(next['fields'] as Map);
    if (fields['values'] is List) {
      fields['values'] = [
        jsonEncode(
          await values(
            jsonDecode((fields['values'] as List).first as String) as Map,
          ),
        ),
      ];
    }
    next['fields'] = fields;
  }
  return next;
}

Future<Map<String, dynamic>> localOperationResult(
  Map<String, dynamic> operation,
  OfflineDatabase db,
) async {
  final path = operation['path'] as String;
  final value = operationValues(operation);
  final id = -(operation['id'] as int);
  final at = operation['created_at'] as String;
  final result = <String, dynamic>{
    'id': id,
    '_pending': operation['state'] != 'confirmed',
    'operation_key': operation['operation_key'],
  };
  if (path.startsWith('workspace/resources/')) {
    result['kind'] = path.split('/')[2];
    return result;
  }
  if (path.startsWith('treatments/')) {
    return {
      ...result,
      'medication_id': id,
      'taken_at': value['taken_at'] ?? at,
      'recorded_at': at,
      'status': path.endsWith('/skip/') ? 'skipped' : 'given',
    };
  }
  if (path == 'milestones/observation/') return {...result, 'saved': true};
  if (path == 'countdowns/start/') {
    final snapshots = await db.db.query(
      'snapshots',
      where: 'scope=? AND path LIKE ?',
      whereArgs: [db.scope, 'countdowns/%'],
    );
    Map? preset;
    for (final row in snapshots) {
      final data = jsonDecode(row['body'] as String) as Map;
      preset ??= (data['presets'] as List? ?? [])
          .whereType<Map>()
          .where((p) => p['id'] == value['preset_id'])
          .firstOrNull;
    }
    final duration = (preset?['minutes'] as int? ?? 1) * 60;
    final start = DateTime.parse(value['started_at'] as String? ?? at);
    return {
      ...result,
      'preset_id': value['preset_id'],
      'child_id': value['child_id'],
      'child': '',
      'reason': preset?['reason'] ?? '',
      'duration_seconds': duration,
      'started_at': start.toIso8601String(),
      'due_at': start.add(Duration(seconds: duration)).toIso8601String(),
      'ended_at': null,
      'status': 'running',
      'notes': '',
      'version': 1,
      'owner': '',
      'elapsed_seconds': 0,
    };
  }
  if (path.startsWith('countdown-presets/')) {
    return {
      ...result,
      ...value,
      'version': (value['version'] as int? ?? 0) + 1,
    };
  }
  if (path == 'custom-activities/start/') {
    final catalog = (await db.snapshot('custom-activities/'))?['data'] as Map?;
    final definition = (catalog?['definitions'] as List? ?? [])
        .whereType<Map>()
        .where((d) => d['revision_id'] == value['revision_id'])
        .firstOrNull;
    return {
      ...result,
      'child_name': '',
      'child_id': value['child_id'],
      'definition_id': definition?['id'],
      'revision_id': value['revision_id'],
      'name': definition?['name'] ?? '',
      'category_id': definition?['category_id'],
      'category_name': definition?['category_name'] ?? '',
      'started_at': value['started_at'],
      'ended_at': null,
      'duration_seconds': null,
      'notes': '',
      'answers': {},
      'fields': definition?['fields'] ?? [],
      'areas': definition?['areas'] ?? [],
      'version': 1,
    };
  }
  final countdown = RegExp(
    r'^countdowns/(-?\d+)/(cancel|notes)/$',
  ).firstMatch(path);
  final activity = RegExp(
    r'^custom-activities/entries/(-?\d+)/finish/$',
  ).firstMatch(path);
  if (countdown != null || activity != null) {
    final match = countdown ?? activity!;
    final target = int.parse(match[1]!);
    final base = await offlineRecord(
      db,
      target,
      countdown != null ? 'countdowns/' : 'custom-activities/entries/',
    );
    if (base != null) {
      final next = {
        ...base,
        ...value,
        '_pending': true,
        'id': target,
        'version': (base['version'] as int? ?? 1) + 1,
      };
      if (countdown != null && countdown[2] == 'cancel') {
        next['status'] = 'cancelled';
        next['ended_at'] = value['cancelled_at'] ?? at;
      }
      return next;
    }
    throw UnresolvedLocalReference();
  }
  return {...result, ...value};
}

Future<Map<String, dynamic>?> offlineRecord(
  OfflineDatabase db,
  int id,
  String prefix,
) async {
  if (id < 0) {
    final operations = await db.operations(includeConfirmed: true);
    final created = operations.where((o) => o['id'] == -id).firstOrNull;
    if (created != null) return localOperationResult(created, db);
  }
  final snapshots = await db.db.query(
    'snapshots',
    where: 'scope=? AND path LIKE ?',
    whereArgs: [db.scope, '$prefix%'],
  );
  for (final snapshot in snapshots.reversed) {
    final data = jsonDecode(snapshot['body'] as String) as Map;
    if (data['id'] == id) return Map<String, dynamic>.from(data);
    for (final row in (data['items'] as List? ?? [])) {
      if (row is Map && row['id'] == id) return Map<String, dynamic>.from(row);
    }
  }
  return null;
}

Future<Map<String, dynamic>?> projectOffline(
  String path,
  Map<String, dynamic>? source,
  List<Map<String, dynamic>> operations,
  OfflineDatabase db,
  DateTime now,
) async {
  var data = source == null
      ? null
      : jsonDecode(jsonEncode(source)) as Map<String, dynamic>;
  final uri = Uri.parse(path);
  final child = uri.queryParameters['child_id'];
  final active = operations
      .where(
        (o) => !['failed', 'conflict', 'authentication'].contains(o['state']),
      )
      .toList();
  final detail = RegExp(
    r'^workspace/resources/([^/]+)/(-\d+)/$',
  ).firstMatch(uri.path);
  if (detail != null) {
    final created = (await db.operations(
      includeConfirmed: true,
    )).where((o) => o['id'] == -int.parse(detail[2]!)).firstOrNull;
    if (created != null) {
      final value = operationValues(created);
      final template = await db.snapshot(
        'workspace/forms/${detail[1]}/?child_id=${value['child']}',
      );
      if (template != null) {
        data = Map<String, dynamic>.from(template['data'] as Map);
        data['fields'] = [
          for (final field in data['fields'] as List)
            {
              ...field as Map,
              if (value.containsKey(field['name']))
                'value': value[field['name']],
            },
        ];
        data['instants'] = {
          for (final key in ['time', 'start', 'end'])
            if (value[key] != null) key: value[key],
        };
        data['id'] = int.parse(detail[2]!);
        data['_pending'] = created['state'] != 'confirmed';
        data['attachments'] = [
          for (final (index, file)
              in ((created['payload'] as Map)['files'] as List? ?? []).indexed)
            {
              'id': -(index + 1),
              'name': file['name'],
              'size': file['size'],
              'is_image': false,
              'url': '/offline/${created['operation_key']}/attachments/$index/',
            },
        ];
      }
    }
  }
  final countdownDetail = RegExp(r'^countdowns/(-\d+)/$').firstMatch(uri.path);
  if (countdownDetail != null) {
    data = await offlineRecord(
      db,
      int.parse(countdownDetail[1]!),
      'countdowns/',
    );
  }
  final timerMatch = RegExp(
    r'^workspace/timers/(-\d+)/status/',
  ).firstMatch(path);
  if (timerMatch != null) {
    final operation = active
        .where((o) => o['id'] == -int.parse(timerMatch[1]!))
        .firstOrNull;
    if (operation == null) return null;
    final value = operationValues(operation);
    return {
      'id': int.parse(timerMatch[1]!),
      'name': value['name'],
      'child': '',
      'owner': '',
      'start_at': value['start'],
      'server_now': now.toUtc().toIso8601String(),
      'duration_seconds': now
          .difference(DateTime.parse(value['start'] as String))
          .inSeconds,
      'active': true,
      'can_change': true,
      'can_delete': true,
      'can_convert': true,
      '_pending': true,
    };
  }
  if (data == null) return null;
  for (final operation in active) {
    final destination = operation['path'] as String;
    final value = operationValues(operation);
    final id = -(operation['id'] as int);
    final resource = RegExp(
      r'^workspace/resources/([^/]+)/$',
    ).firstMatch(destination)?[1];
    if (resource != null && (child == null || '${value['child']}' == child)) {
      final template =
          (await db.snapshot(
                'workspace/forms/$resource/?child_id=${value['child']}',
              ))?['data']
              as Map?;
      final at = value['time'] ?? value['start'] ?? operation['created_at'];
      final start = DateTime.tryParse('${value['start']}');
      final end = DateTime.tryParse('${value['end']}');
      final row = <String, dynamic>{
        'id': id,
        'name': value['name'] ?? '',
        'label': template?['label'] ?? resource,
        'child_id': value['child'],
        'kind': resource,
        'at': at,
        'time': at,
        'notes': value['notes'] ?? value['note'] ?? '',
        'tags': [],
        'details': [
          if (resource == 'changes' && (value['rash_severity'] ?? '') != '')
            for (final field in template?['fields'] as List? ?? [])
              if (field['name'] == 'rash_severity')
                for (final option in field['options'] as List? ?? [])
                  if (option['value'] == value['rash_severity'])
                    {'label': field['label'], 'value': option['label']},
        ],
        'duration_seconds': start != null && end != null
            ? end.difference(start).inSeconds
            : 0,
        'edit_path': '/api/v2/workspace/resources/$resource/$id/',
        '_pending': operation['state'] != 'confirmed',
        'active': resource == 'timers',
        '_values': value,
      };
      if (uri.path == 'workspace/history/' &&
          resource != 'timers' &&
          (uri.queryParameters['page'] ?? '1') == '1') {
        final remoteId = (operation['result'] as Map?)?['id'];
        if (remoteId != null) {
          (data['records'] as List).removeWhere(
            (existing) => '${existing['id']}' == '$resource:$remoteId',
          );
        }
        (data['records'] as List).insert(0, {...row, 'id': '$resource:$id'});
        data['count'] = (data['count'] as int) + 1;
      }
      if (uri.path == 'workspace/resources/$resource/' &&
          (uri.queryParameters['page'] ?? '1') == '1') {
        final remoteId = (operation['result'] as Map?)?['id'];
        if (remoteId != null) {
          (data['rows'] as List).removeWhere(
            (existing) => existing['id'] == remoteId,
          );
        }
        (data['rows'] as List).insert(0, row);
        data['count'] = (data['count'] as int) + 1;
      }
    }
    final edit = RegExp(
      r'^workspace/resources/([^/]+)/(-?\d+)/(delete/)?$',
    ).firstMatch(destination);
    if (edit != null) {
      final resource = edit[1]!;
      final target = edit[2]!;
      final deleted = edit[3] != null;
      if (uri.path == 'workspace/resources/$resource/$target/' && !deleted) {
        data['fields'] = [
          for (final field in data['fields'] as List)
            {
              ...field as Map,
              if (value.containsKey(field['name']))
                'value': value[field['name']],
            },
        ];
        data['_pending'] = true;
      }
      final list = uri.path == 'workspace/history/'
          ? data['records']
          : uri.path == 'workspace/resources/$resource/'
          ? data['rows']
          : null;
      if (list is List) {
        bool matches(dynamic row) =>
            '${row['id']}' == target ||
            '${row['id']}' == '$resource:$target' ||
            '${row['id']}' == 'local:$target';
        if (deleted) {
          list.removeWhere(matches);
        } else {
          for (final row in list.where(matches)) {
            row['notes'] = value['notes'] ?? value['note'] ?? row['notes'];
            row['_pending'] = true;
            row['_values'] = value;
            row['at'] =
                value['time'] ?? value['start'] ?? value['date'] ?? row['at'];
          }
        }
      }
    }
    final consumed =
        ((operation['payload'] as Map)['form'] as Map?)?['timer_id'];
    if (consumed != null && uri.path == 'workspace/resources/timers/') {
      final timerId = int.tryParse('$consumed');
      int? remote;
      if (timerId != null && timerId < 0) {
        final result = await db.resultFor(timerId);
        remote = result?['id'] as int?;
      }
      (data['rows'] as List).removeWhere(
        (row) =>
            '${row['id']}' == '$consumed' ||
            (remote != null && row['id'] == remote),
      );
    }
    final eventEdit = RegExp(
      r'^workspace/resources/events/(-?\d+)/(delete/)?$',
    ).firstMatch(destination);
    if ((uri.path == 'calendar/' || uri.path == 'upcoming/') &&
        (resource == 'events' || eventEdit != null) &&
        (child == null || '${value['child']}' == child)) {
      final target = eventEdit?[1] ?? '$id';
      final groups = uri.path == 'calendar/' ? data['days'] as List : [data];
      final start = DateTime.tryParse('${value['start']}')?.toLocal();
      final end = DateTime.tryParse('${value['end']}')?.toLocal();
      for (final day in groups) {
        final events = day['events'] as List;
        events.removeWhere((row) => '${row['id']}' == target);
        if (eventEdit?[2] != null ||
            value['cancelled'] == true ||
            start == null) {
          continue;
        }
        final date = DateTime.tryParse('${day['date']}');
        if (date != null &&
            !(start.isBefore(date.add(const Duration(days: 1))) &&
                (end ?? start.add(const Duration(seconds: 1))).isAfter(date))) {
          continue;
        }
        events.add({
          'id': target,
          'title': value['title'] ?? '',
          'detail': value['location'] ?? '',
          'at': start.toIso8601String(),
          'end': end?.toIso8601String(),
          'child': '',
          '_pending': true,
        });
      }
    }
    if (['upcoming/', 'calendar/'].contains(uri.path) &&
        destination.startsWith('treatments/')) {
      final treatment = int.tryParse(destination.split('/')[1]);
      final doses = uri.path == 'calendar/'
          ? [for (final day in data['days'] as List) ...day['doses'] as List]
          : data['doses'] as List? ?? [];
      for (final dose in doses) {
        if (dose['treatment_id'] == treatment &&
            (value['scheduled_at'] == null ||
                DateTime.parse(dose['at'] as String).isAtSameMomentAs(
                  DateTime.parse(value['scheduled_at'] as String),
                ))) {
          dose['_pending'] = true;
        }
      }
    }
    if (uri.path == 'milestones/' &&
        destination == 'milestones/observation/' &&
        '${value['child_id']}' == child) {
      for (final row in (data['items'] as List? ?? [])) {
        if (row['code'] == value['code']) {
          row['achieved_on'] = value['achieved'] == true ? value['day'] : null;
          row['_pending'] = true;
          if (value['achieved'] == true) row['status'] = 'achieved';
        }
      }
    }
    if (uri.path == 'countdowns/' &&
        destination == 'countdowns/start/' &&
        (uri.queryParameters['page'] ?? '1') == '1' &&
        '${value['child_id']}' == child) {
      (data['items'] as List).insert(
        0,
        await localOperationResult(operation, db),
      );
      data['total'] = (data['total'] as int) + 1;
    }
    if (uri.path == 'custom-activities/entries/' &&
        destination == 'custom-activities/start/' &&
        (uri.queryParameters['page'] ?? '1') == '1' &&
        '${value['child_id']}' == child) {
      (data['items'] as List).insert(
        0,
        await localOperationResult(operation, db),
      );
      data['total'] = (data['total'] as int) + 1;
    }
    final countdownChange = RegExp(
      r'^countdowns/(-?\d+)/(cancel|notes)/$',
    ).firstMatch(destination);
    final activityChange = RegExp(
      r'^custom-activities/entries/(-?\d+)/finish/$',
    ).firstMatch(destination);
    if ((uri.path == 'countdowns/' && countdownChange != null) ||
        (uri.path == 'custom-activities/entries/' && activityChange != null)) {
      final target = int.parse((countdownChange ?? activityChange!)[1]!);
      final replacement = await localOperationResult(operation, db);
      final items = data['items'] as List;
      final index = items.indexWhere((row) => row['id'] == target);
      if (index >= 0) {
        items[index] = replacement;
      } else if ('${replacement['child_id']}' == child) {
        items.insert(0, replacement);
      }
    }
    if (uri.path == 'treatments/' && destination.endsWith('/activation/')) {
      final target = int.tryParse(destination.split('/')[1]);
      for (final row in (data['items'] as List? ?? [])) {
        if (row['id'] == target) {
          row['active'] = value['active'];
          row['_pending'] = true;
        }
      }
    }
  }
  if (uri.path == 'countdowns/') {
    final filter = uri.queryParameters['status'] ?? 'running';
    (data['items'] as List).removeWhere(
      (row) => filter == 'history'
          ? row['status'] == 'running'
          : filter != 'all' && row['status'] != filter,
    );
  }
  if (uri.path == 'custom-activities/entries/') {
    final filter = uri.queryParameters['status'];
    (data['items'] as List).removeWhere(
      (row) => filter == 'running'
          ? row['ended_at'] != null
          : filter == 'completed' && row['ended_at'] == null,
    );
  }
  return data;
}
