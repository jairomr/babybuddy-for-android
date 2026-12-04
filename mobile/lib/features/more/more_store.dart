import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../core/network/babybuddy_api.dart';

class MoreStore extends ChangeNotifier {
  MoreStore(this.api, this.childId, this.path);
  final BabyBuddyApi api;
  final String childId, path;
  Map<String, dynamic>? data;
  Object? error;
  bool busy = false, uncertain = false, _disposed = false;
  void changed() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load() async {
    if (busy) return;
    busy = true;
    error = null;
    changed();
    try {
      data = await api.request(path);
      uncertain = false;
    } catch (e) {
      error = e;
    } finally {
      busy = false;
      changed();
    }
  }

  Future<bool> write(String destination, Map<String, dynamic> values) async {
    if (busy || uncertain) return false;
    busy = true;
    error = null;
    changed();
    var saved = false;
    try {
      await api.request(destination, json: values);
      saved = true;
    } catch (e) {
      error = e;
      uncertain = e is ApiException && e.uncertain;
    } finally {
      busy = false;
      changed();
    }
    if (saved) await load();
    return saved;
  }

  Future<bool> saveProfile(
    Map<String, dynamic> changes, {
    ApiUpload? picture,
  }) async {
    if (busy || uncertain || data?['can_change'] != true) return false;
    busy = true;
    error = null;
    changed();
    var saved = false;
    try {
      final latest = await api.request(path);
      if (latest['id'].toString() != childId || latest['kind'] != 'children') {
        throw const ApiException(404);
      }
      if (latest['can_change'] != true) throw const ApiException(403);
      final original = {
        for (final f in data!['fields'] as List) f['name']: f['value'],
      };
      final fields = latest['fields'] as List;
      final values = <String, dynamic>{};
      for (final f in fields) {
        final name = f['name'] as String;
        if (f['type'] == 'file' || f['disabled'] == true) continue;
        if (changes.containsKey(name) && original[name] != f['value']) {
          throw const ApiException(409);
        }
        values[name] = changes.containsKey(name) ? changes[name] : f['value'];
      }
      if (picture != null) {
        final before = (data!['fields'] as List)
            .where((f) => f['name'] == 'picture')
            .firstOrNull;
        final after = fields.where((f) => f['name'] == 'picture').firstOrNull;
        if (after == null ||
            latest['uploads_enabled'] != true ||
            before?['file_url'] != after['file_url']) {
          throw const ApiException(409);
        }
        await api.multipart(
          path,
          fields: {
            'values': [jsonEncode(values)],
          },
          files: [picture],
          fileField: 'picture',
        );
      } else {
        await api.request(path, form: {'values': jsonEncode(values)});
      }
      saved = true;
    } catch (e) {
      error = e;
      uncertain = e is ApiException && (e.uncertain || e.status == 409);
    } finally {
      busy = false;
      changed();
    }
    return saved;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
