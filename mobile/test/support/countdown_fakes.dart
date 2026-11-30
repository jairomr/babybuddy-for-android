import 'dart:async';
import 'dart:convert';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/session/session_storage.dart';

final countdownNow = DateTime.utc(2026, 11, 29, 12);
Map<String, dynamic> presetFixture() => {
  'id': 1,
  'reason': 'Arroto',
  'minutes': 20,
  'active': true,
  'version': 1,
};
Map<String, dynamic> activityFixture({String status = 'running'}) => {
  'id': 1,
  'preset_id': 1,
  'child_id': 7,
  'child': 'Test Child',
  'reason': 'Arroto',
  'duration_seconds': 1200,
  'started_at': countdownNow.toIso8601String(),
  'due_at': countdownNow.add(const Duration(minutes: 20)).toIso8601String(),
  'ended_at': status == 'running'
      ? null
      : countdownNow.add(const Duration(minutes: 20)).toIso8601String(),
  'status': status,
  'notes': '',
  'version': 1,
  'elapsed_seconds': status == 'running' ? 0 : 1200,
  'owner': 'fixture',
};

class CountdownMemoryStorage extends SessionStorage {
  final values = <String, String>{};
  @override
  Future<Map<String, dynamic>?> read(String key) async => values[key] == null
      ? null
      : jsonDecode(values[key]!) as Map<String, dynamic>;
  @override
  Future<void> write(String key, Map<String, dynamic> value) async {
    values[key] = jsonEncode(value);
  }
}

class CountdownFakeApi extends BabyBuddyApi {
  CountdownFakeApi() : super('https://example.invalid') {
    username = 'fixture';
  }
  bool loseStart = false;
  Completer<Map<String, dynamic>>? delayedRead;
  int reads = 0;
  final starts = <Map<String, dynamic>>[];
  Map<String, dynamic>? item;
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path.startsWith('countdowns/?')) {
      reads++;
      final delayed = delayedRead;
      delayedRead = null;
      if (delayed != null) return delayed.future;
      final visible =
          item != null &&
          (path.contains('status=history')
              ? item!['status'] != 'running'
              : item!['status'] == 'running');
      return {
        'server_now': countdownNow.toIso8601String(),
        'items': visible ? [item] : [],
        'total': visible ? 1 : 0,
        'presets': [presetFixture()],
        'can_start': true,
        'can_change': true,
        'can_create_preset': true,
        'can_edit_preset': true,
      };
    }
    if (path == 'countdowns/start/') {
      starts.add(Map.from(json!));
      item ??= activityFixture();
      if (loseStart) {
        loseStart = false;
        throw const ApiException(0, uncertain: true);
      }
      return Map.from(item!);
    }
    if (path.endsWith('/notes/')) {
      if (json!['version'] != item!['version']) throw const ApiException(409);
      item = {
        ...item!,
        'notes': json['notes'],
        'version': (item!['version'] as int) + 1,
      };
      return item!;
    }
    if (path.endsWith('/cancel/')) {
      item = activityFixture(status: 'cancelled');
      return item!;
    }
    if (path == 'countdowns/1/') return item!;
    if (path.startsWith('countdown-presets/')) return presetFixture();
    throw const ApiException(404);
  }
}
