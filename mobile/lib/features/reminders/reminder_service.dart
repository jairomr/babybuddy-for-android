import 'diaper_stock_alerts.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../core/network/babybuddy_api.dart';
import '../../core/network/care_records.dart';
import '../session/session_storage.dart';
import 'care_gap_store.dart';

/// Read-only projection: a reminder never records a medication administration.
List<Map<String, dynamic>> reminderPlan(
  Map<String, dynamic> agenda, {
  required String scope,
  required DateTime deviceNow,
}) {
  final serverNow = DateTime.parse(agenda['server_now'] as String);
  final offset = serverNow.difference(deviceNow);
  final plan = <String, Map<String, dynamic>>{};
  for (final kind in ['events', 'doses']) {
    for (final raw in agenda[kind] as List) {
      final row = raw as Map<String, dynamic>;
      if (row['taken_at'] != null ||
          row['status'] == 'skipped' ||
          (kind == 'doses' && row['_pending'] == true)) {
        continue;
      }
      final at = DateTime.parse(row['at'] as String);
      if (!at.isAfter(serverNow)) continue;
      final due = at.subtract(Duration(minutes: kind == 'events' ? 15 : 0));
      // If an event is less than 15 minutes away, notify once shortly after sync.
      final trigger = due.isAfter(serverNow)
          ? due.subtract(offset)
          : deviceNow.add(const Duration(seconds: 2));
      final key = '$scope|$kind|${row['id']}|${row['at']}';
      plan[key] = {
        'key': key,
        'kind': kind,
        'title': row['title'],
        'body': '${row['child']} · ${row['detail']}',
        'at': trigger.millisecondsSinceEpoch,
        'expires': at
            .subtract(offset)
            .add(const Duration(hours: 1))
            .millisecondsSinceEpoch,
      };
    }
  }
  return plan.values.toList()
    ..sort((a, b) => (a['at'] as int).compareTo(b['at'] as int));
}

/// A deadline reminder does not assert that the caregiver completed the care.
Map<String, dynamic> countdownReminder(
  Map<String, dynamic> row, {
  required String scope,
  required DateTime serverNow,
  required DateTime deviceNow,
}) {
  final due = DateTime.parse(row['due_at'] as String);
  final offset = serverNow.difference(deviceNow);
  return {
    'key': '$scope|countdowns|${row['id']}|${row['due_at']}',
    'kind': 'countdowns',
    'title': row['reason'],
    'body': row['child'],
    'at': due.subtract(offset).millisecondsSinceEpoch,
    'expires': due
        .subtract(offset)
        .add(const Duration(hours: 1))
        .millisecondsSinceEpoch,
    'cancelled': row['status'] == 'cancelled',
  };
}

class ReminderService {
  ReminderService(this.api, {SessionStorage storage = const SessionStorage()})
    : gaps = CareGapStore(storage, '${api.base}|${api.username}');
  final CareGapStore gaps;
  final BabyBuddyApi api;
  static const channel = MethodChannel('org.babybuddy.preview/reminders');
  static int _generation = 0;
  Object? error;
  Duration _serverOffset = Duration.zero;
  Future<void>? _flight;
  int? _flightGeneration;

  static bool get supported => defaultTargetPlatform == TargetPlatform.android;

  Future<Map<String, dynamic>> status() async {
    if (!supported) {
      return {
        'supported': false,
        'enabled': false,
        'allowed': false,
        'exact': false,
      };
    }
    try {
      return Map<String, dynamic>.from(
        await channel.invokeMapMethod<String, dynamic>('status') ?? {},
      );
    } on MissingPluginException {
      return {'enabled': false, 'allowed': false, 'exact': false};
    }
  }

  Future<void> setEnabled(bool enabled) async {
    if (!supported) throw UnsupportedError('Local reminders are Android-only');
    _generation++;
    await channel.invokeMethod<bool>('enable', enabled);
    if (enabled) {
      try {
        await _flight;
      } catch (_) {
        /* Retry with the new preference. */
      }
      await sync();
    }
  }

  Future<void> sync() {
    final running = _flight;
    if (running != null && _flightGeneration != _generation) {
      // A live change invalidated the running read. Its caller needs a new
      // reconciliation, not the completion of the discarded response.
      return running.catchError((Object _) {}).then((_) => sync());
    }
    _flightGeneration = _generation;
    return _flight ??= _sync().whenComplete(() => _flight = null);
  }

  Future<void> _sync() async {
    final generation = _generation;
    try {
      final enabled = (await status())['enabled'] == true;
      // Profile thresholds also drive colors when Android notifications are off.
      final dashboard = await api.request('dashboard/');
      if (generation != _generation) return;
      final gapNow =
          DateTime.tryParse(dashboard['server_now'] as String? ?? '') ??
          DateTime.now().add(_serverOffset);
      _serverOffset = gapNow.difference(DateTime.now());
      await _cacheProfiles(
        dashboard['children'] as List,
        valid: () => generation == _generation,
      );
      if (generation != _generation) return;
      if (!enabled) {
        error = null;
        return;
      }
      // Reconcile interval alarms before unrelated calendars/countdowns/stock.
      // Never re-arm an old cached anchor while reading its replacement.
      await _refreshGaps(gapNow, generation);
      if (generation != _generation) return;
      await _replaceGaps(DateTime.now().add(_serverOffset));
      if (generation != _generation) return;
      // All accessible children, independent of the selected child in the UI.
      final data = await api.request('upcoming/?dose_days=3');
      final receivedAt = DateTime.now();
      if (generation != _generation) return;
      final counts = await _countdowns(
        DateTime.parse(data['server_now'] as String),
      );
      if (generation != _generation) return;
      final now = DateTime.now();
      data['server_now'] = DateTime.parse(
        data['server_now'] as String,
      ).add(now.difference(receivedAt)).toIso8601String();
      final items = reminderPlan(
        data,
        scope: '${api.base}|${api.username}',
        deviceNow: now,
      );
      final serverNow = DateTime.parse(data['server_now'] as String);
      _serverOffset = serverNow.difference(now);
      for (final row in counts) {
        final item = countdownReminder(
          row,
          scope: '${api.base}|${api.username}',
          serverNow: serverNow,
          deviceNow: now,
        );
        if (item['cancelled'] != true &&
            (item['expires'] as int) > now.millisecondsSinceEpoch) {
          items.add(item);
        }
      }
      items.addAll(
        diaperReminderPlan(
          await readDiaperAlerts(api),
          scope: gaps.scope,
          deviceNow: now,
        ),
      );
      items.addAll(
        careGapPlan(
          await gaps.read(),
          scope: gaps.scope,
          serverNow: serverNow,
          deviceNow: now,
        ),
      );
      if (generation != _generation) return;
      items.sort((a, b) => (a['at'] as int).compareTo(b['at'] as int));
      // Bound Android alarms even for unusually frequent treatment schedules.
      // 36 hours is conservative across server time zones and DST transitions.
      var until = now.add(const Duration(hours: 36)).millisecondsSinceEpoch;
      if (items.length > 256 && (items[256]['at'] as int) < until) {
        until = items[256]['at'] as int;
      }
      await channel.invokeMethod<void>('replace', {
        'items': items.take(256).toList(),
        'syncedAt': now.millisecondsSinceEpoch,
        'until': until,
      });
      error = null;
    } catch (e) {
      error = e;
      if (e is ApiException && [401, 403].contains(e.status)) await clear();
      rethrow;
    }
  }

  Future<void> _refreshGaps(DateTime now, int generation) async {
    final children = await gaps.read();
    final updates = <String, Map<String, dynamic>>{};
    for (final child in children.entries) {
      final settings = child.value as Map;
      for (final kind in ['feeding', 'diaper']) {
        if (settings['${kind}Enabled'] != true) continue;
        final last = await latestCareRecord(
          api,
          child.key,
          kind == 'feeding' ? 'feedings' : 'changes',
          now,
        );
        (updates[child.key] ??= {})['${kind}Last'] = last
            ?.toUtc()
            .toIso8601String();
        if (generation != _generation) return;
      }
    }
    await gaps.update((data) {
      for (final update in updates.entries) {
        (data[update.key] as Map?)?.addAll(update.value);
      }
    }, valid: () => generation == _generation);
  }

  Future<void> refreshProfiles() async {
    final generation = _generation;
    final dashboard = await api.request('dashboard/');
    if (generation != _generation) return;
    await updateProfiles(
      dashboard['children'] as List,
      serverNow: DateTime.tryParse(dashboard['server_now'] as String? ?? ''),
      refreshRecords: true,
    );
  }

  Future<void> updateProfiles(
    List children, {
    DateTime? serverNow,
    bool refreshRecords = false,
  }) async {
    final generation = ++_generation;
    if (serverNow != null) {
      _serverOffset = serverNow.difference(DateTime.now());
    }
    await _cacheProfiles(children, valid: () => generation == _generation);
    if (generation != _generation) return;
    try {
      if (refreshRecords) {
        await _refreshGaps(DateTime.now().add(_serverOffset), generation);
      }
      if (generation != _generation) return;
      await _replaceGaps(DateTime.now().add(_serverOffset));
    } catch (e) {
      error = e;
    }
  }

  Future<void> _cacheProfiles(List children, {bool Function()? valid}) =>
      gaps.update((data) {
        final ids = children.map((child) => '${child['id']}').toSet();
        data.removeWhere((key, _) => !ids.contains(key));
        for (final child in children) {
          final id = '${child['id']}';
          data[id] = {...?data[id] as Map?, ...childGapSettings(child as Map)};
        }
      }, valid: valid);

  Future<void> _replaceGaps(DateTime serverNow) async {
    final generation = _generation;
    final settings = await gaps.read();
    if (generation != _generation) return;
    await channel.invokeMethod<void>('replaceCareGaps', {
      'items': careGapPlan(
        settings,
        scope: gaps.scope,
        serverNow: serverNow,
        deviceNow: DateTime.now(),
      ),
    });
  }

  Future<void> recordCare(
    String childId,
    String kind,
    DateTime at, {
    DateTime? serverNow,
  }) async {
    if (kind != 'feedings' && kind != 'changes') return;
    _generation++;
    try {
      await gaps.update((data) {
        final row = data[childId] as Map?;
        if (row != null) {
          row[kind == 'feedings' ? 'feedingLast' : 'diaperLast'] = at
              .toUtc()
              .toIso8601String();
        }
      });
      final now = serverNow ?? DateTime.now().add(_serverOffset);
      _serverOffset = now.difference(DateTime.now());
      await _replaceGaps(now);
    } catch (e) {
      // Saving care succeeded; an alarm failure must never invite a duplicate save.
      error = e;
    }
  }

  Future<List<Map<String, dynamic>>> _countdowns(DateTime serverNow) async {
    // Presets allow at most 24 hours; include the one-hour delivery grace period.
    final since = Uri.encodeQueryComponent(
      serverNow.subtract(const Duration(hours: 25)).toUtc().toIso8601String(),
    );
    final rows = <Map<String, dynamic>>[];
    for (var page = 1; ; page++) {
      Map<String, dynamic> data;
      try {
        data = await api.request(
          'countdowns/?status=all&since=$since&page=$page',
        );
      } on ApiException catch (e) {
        if (e.status == 403 || e.status == 404) return [];
        rethrow;
      }
      rows.addAll(
        (data['items'] as List).map((v) => Map<String, dynamic>.from(v as Map)),
      );
      if (page * 20 >= (data['total'] as int)) return rows;
    }
  }

  Future<void> updateCountdown(
    Map<String, dynamic> row,
    DateTime serverNow,
  ) async {
    // Invalidate an older full refresh so it cannot undo this acknowledged action.
    _generation++;
    try {
      final item = countdownReminder(
        row,
        scope: '${api.base}|${api.username}',
        serverNow: serverNow,
        deviceNow: DateTime.now(),
      );
      await channel.invokeMethod<void>('updateCountdown', item);
      error = null;
    } catch (e) {
      error = e;
    }
  }

  Future<void> removeDose(String id) async {
    _generation++;
    try {
      await channel.invokeMethod<void>('removeDose', {
        'prefix': '${api.base}|${api.username}|doses|$id|',
      });
      error = null;
    } catch (e) {
      // The outcome is saved; do not turn an alarm error into a duplicate write.
      error = e;
    }
  }

  Future<void> syncQuietly() async {
    try {
      await sync();
    } catch (_) {
      /* Retain last valid schedule on network failure. */
    }
  }

  static Future<void> clear() async {
    _generation++;
    try {
      await channel.invokeMethod<void>('clear');
    } on MissingPluginException {
      /* Tests/non-Android. */
    }
  }
}
