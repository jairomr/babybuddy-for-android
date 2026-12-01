import 'dart:async';
import 'dart:convert';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'notes_fakes.dart';

final bathNow = DateTime.utc(2026, 11, 30, 12);

class BathMemoryStorage extends NotesMemoryStorage {
  bool failWrite = false, failDelete = false;
  @override
  Future<void> write(String key, Map<String, dynamic> value) async {
    if (failWrite) throw StateError('storage');
    await super.write(key, value);
  }

  @override
  Future<void> delete(String key) async {
    if (failDelete) throw StateError('storage');
    await super.delete(key);
  }
}

class BathFakeApi extends BabyBuddyApi {
  BathFakeApi() : super('https://bath.invalid') {
    username = 'fixture';
  }
  bool supported = true, canAdd = true, canView = true, empty = false;
  Object? failure, writeFailure;
  Completer<void>? pending;
  final writes = <Map<String, dynamic>>[];
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (form != null) {
      writes.add(jsonDecode(form['values']!) as Map<String, dynamic>);
      await pending?.future;
      if (writeFailure != null) throw writeFailure!;
      return {'id': 3};
    }
    if (failure != null) throw failure!;
    if (path == 'workspace/') {
      return {
        'resources': [
          if (supported)
            {'kind': 'baths', 'can_add': canAdd, 'can_view': canView},
        ],
      };
    }
    if (path.startsWith('baths/summary/')) {
      return {
        'latest_at': empty
            ? null
            : bathNow.subtract(const Duration(hours: 2)).toIso8601String(),
        'server_now': bathNow.toIso8601String(),
      };
    }
    return {
      'rows': [
        if (!empty)
          {
            'id': 1,
            'at': bathNow.subtract(const Duration(hours: 2)).toIso8601String(),
            'notes': 'Observed',
          },
      ],
      'count': empty ? 0 : 2,
      'page_size': 1,
    };
  }
}
