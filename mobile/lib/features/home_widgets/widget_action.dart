import '../reminders/care_gap_store.dart';
import 'widget_records.dart';
import 'dart:convert';
import '../../core/network/babybuddy_api.dart';
import '../care/api_care_store.dart';
import '../care/care_store.dart';

/// Uses the existing authenticated API without touching app drafts or selection.
class WidgetAction {
  WidgetAction(this.api, {DateTime Function()? deviceClock})
    : _deviceClock = deviceClock ?? DateTime.now;
  final BabyBuddyApi api;
  final DateTime Function() _deviceClock;
  DateTime? savedAt;
  Future<Map<String, dynamic>> execute(Map<String, dynamic> target) async {
    await api.enableOffline();
    final local = api.offline;
    if (local != null) await local.synchronize(probe: true);
    if ((local == null ? !await api.session() : local.authenticationRequired) ||
        '${api.base}|${api.username}' != target['scope']) {
      throw const ApiException(401);
    }
    final child = target['child'] as String;
    final dashboard = await api.request('dashboard/');
    if (!(dashboard['children'] as List).any((c) => '${c['id']}' == child)) {
      throw const ApiException(403);
    }
    final profile = childGapSettings(
      (dashboard['children'] as List).firstWhere((c) => '${c['id']}' == child)
          as Map,
    );
    final action = target['operation'];
    Map<String, dynamic>? records;
    final pendingKey = target['pendingOperationKey'] as String?;
    final pendingOperation = pendingKey == null
        ? null
        : await local?.database.findOperation(pendingKey);
    final delivery = <String, dynamic>{};
    if (pendingOperation != null) {
      if ([
        'failed',
        'conflict',
        'authentication',
      ].contains(pendingOperation['state'])) {
        throw ApiException(pendingOperation['error'] as int? ?? 409);
      }
      delivery['pending'] = pendingOperation['state'] != 'confirmed';
      if (target['action'] == 'diaper') {
        delivery['saved'] = pendingOperation['state'] == 'confirmed';
      }
    }
    if (action == 'refresh') {
      final upcoming = await api.request(
        'upcoming/?child_id=$child&dose_days=1',
      );
      records = await widgetRecords(
        api,
        child,
        DateTime.parse(upcoming['server_now'] as String),
        profile,
      );
      if (target['action'] == 'diaper') {
        return {'records': records, ...delivery};
      }
    }
    if (action == 'start' || action == 'refresh') {
      var page = 1;
      while (true) {
        final timers = await api.request(
          'workspace/resources/timers/?child_id=$child&page=$page',
        );
        for (final row in timers['rows'] as List) {
          if (row['active'] == true &&
              timerKind(row['name'] as String) == CareKind.feeding) {
            final status = await api.request(
              'workspace/timers/${row['id']}/status/',
            );
            if (status['active'] == true && status['can_convert'] == true) {
              return {
                'startedAt': status['start_at'],
                'timerId': row['id'],
                'records': records,
                ...delivery,
              };
            }
          }
        }
        if (page * (timers['page_size'] as int) >= (timers['count'] as int)) {
          break;
        }
        page++;
      }
      if (action == 'refresh') {
        return {'startedAt': null, 'records': records, ...delivery};
      }
      final upcoming = await api.request(
        'upcoming/?child_id=$child&dose_days=1',
      );
      final result = await api.saveOperation(
        'workspace/resources/timers/',
        target['operationKey'] as String?,
        form: {
          'values': jsonEncode({
            'child': int.parse(child),
            'name': 'feedings',
            'start': upcoming['server_now'],
          }),
        },
      );
      // The create response confirms the write; no retry if the later read fails.
      return {
        'startedAt': upcoming['server_now'],
        'timerId': result['id'],
        'pending': result['_pending'] == true,
      };
    }
    if (action != 'saveDiaper') throw ArgumentError.value(action);
    final wet = target['wet'] == true;
    final solid = target['solid'] == true;
    const colors = [
      '',
      'black',
      'brown',
      'gray',
      'green',
      'orange',
      'red',
      'white',
      'yellow',
    ];
    if ((!wet && !solid) || !colors.contains(target['color'])) {
      throw const ApiException(422);
    }
    final form = await api.request('workspace/forms/changes/?child_id=$child');
    final values = <String, dynamic>{};
    for (final field in form['fields'] as List) {
      if (field['disabled'] != true && field['type'] != 'file') {
        values[field['name'] as String] = field['value'];
      }
    }
    if (target['rashCream'] == true && !values.containsKey('rash_cream')) {
      throw const ApiException(501);
    }
    final upcoming = await api.request('upcoming/?child_id=$child&dose_days=1');
    final serverOffset = DateTime.parse(
      upcoming['server_now'] as String,
    ).difference(_deviceClock()).inMilliseconds;
    // Use server time and avoid the form display timezone.
    values.addAll({
      'child': int.parse(child),
      'time': upcoming['server_now'],
      'wet': wet,
      'solid': solid,
      'color': target['color'],
      'notes': '',
      if (values.containsKey('rash_cream'))
        'rash_cream': target['rashCream'] == true,
    });
    final saved = await api.saveOperation(
      'workspace/resources/changes/',
      target['operationKey'] as String?,
      form: {'values': jsonEncode(values)},
    );
    savedAt = DateTime.parse(values['time'] as String);
    return {
      'saved': true,
      'pending': saved['_pending'] == true,
      'records': {
        'observedAt': savedAt!.millisecondsSinceEpoch,
        'diaperLast': savedAt!.millisecondsSinceEpoch,
        'serverOffset': serverOffset,
        'feedingMinutes': profile['feedingMinutes'],
        'diaperMinutes': profile['diaperMinutes'],
      },
    };
  }
}
