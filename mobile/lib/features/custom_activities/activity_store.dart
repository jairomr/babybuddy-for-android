import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../core/network/babybuddy_api.dart';
import '../session/session_storage.dart';

List<Map<String, dynamic>> activityRows(dynamic value) => (value as List? ?? [])
    .map((row) => Map<String, dynamic>.from(row as Map))
    .toList();

String activityRequestId() {
  final random = Random.secure();
  final bytes = List.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 15) | 64;
  bytes[8] = (bytes[8] & 63) | 128;
  final hex = bytes.map((v) => v.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

class ActivityStore extends ChangeNotifier {
  ActivityStore(
    this.api,
    this.childId, {
    this.storage = const SessionStorage(),
    DateTime Function()? clock,
    String Function()? requestId,
  }) : clock = clock ?? DateTime.now,
       requestId = requestId ?? activityRequestId;
  final BabyBuddyApi api;
  final String childId;
  final SessionStorage storage;
  final DateTime Function() clock;
  final String Function() requestId;
  Map<String, dynamic> catalog = {};
  List<Map<String, dynamic>> running = [], history = [];
  bool busy = false, loading = false, supported = true, _alive = true;
  Object? error;
  int _generation = 0, page = 1, total = 0;
  Duration _offset = Duration.zero;
  DateTime get now => clock().add(_offset);
  String get scope => 'custom-activities:${api.base}:${api.username}:$childId';
  bool can(String kind, String action) =>
      (catalog['permissions'] as Map?)?[kind]?[action] == true;
  List<Map<String, dynamic>> get definitions =>
      activityRows(catalog['definitions'])
          .where(
            (row) =>
                row['archived'] != true && row['category_archived'] != true,
          )
          .toList();
  void _notify() {
    if (_alive) notifyListeners();
  }

  @override
  void dispose() {
    _alive = false;
    _generation++;
    super.dispose();
  }

  Future<void> load({int? targetPage}) async {
    if (busy || !_alive) return;
    final generation = ++_generation;
    final selectedPage = targetPage ?? page;
    loading = true;
    error = null;
    _notify();
    try {
      final nextCatalog = await api.request('custom-activities/');
      Map<String, dynamic> active = {'items': []},
          past = {'items': [], 'total': 0};
      if ((nextCatalog['permissions'] as Map?)?['entries']?['view'] == true) {
        final results = await Future.wait([
          api.request(
            'custom-activities/entries/?child_id=$childId&status=running&page=1',
          ),
          api.request(
            'custom-activities/entries/?child_id=$childId&status=completed&page=$selectedPage',
          ),
        ]);
        active = results[0];
        past = results[1];
        // Fetch every running page: a hidden timer must never disappear silently.
        final items = activityRows(active['items']);
        for (
          var next = 2;
          items.length < (active['total'] as int? ?? items.length);
          next++
        ) {
          final more = await api.request(
            'custom-activities/entries/?child_id=$childId&status=running&page=$next',
          );
          final rows = activityRows(more['items']);
          if (rows.isEmpty) break;
          items.addAll(rows);
        }
        active['items'] = items;
      }
      if (!_alive || generation != _generation) return;
      catalog = nextCatalog;
      running = activityRows(active['items']);
      history = activityRows(past['items']);
      total = past['total'] as int? ?? 0;
      page = selectedPage;
      if (active['server_now'] != null) {
        _offset = DateTime.parse(
          active['server_now'] as String,
        ).difference(clock());
      }
      supported = true;
    } catch (e) {
      if (_alive && generation == _generation) {
        if (e is ApiException && e.status == 404) {
          supported = false;
        } else {
          error = e;
        }
      }
    } finally {
      if (_alive && generation == _generation) {
        loading = false;
        _notify();
      }
    }
  }

  Future<void> _clear(String key) async {
    try {
      await storage.delete(key);
    } catch (_) {
      /* The confirmed write remains successful. */
    }
  }

  Future<Map<String, dynamic>?> start(Map<String, dynamic> definition) async {
    if (busy) return null;
    busy = true;
    ++_generation;
    _notify();
    final key = '$scope:start:${definition['id']}';
    try {
      final payload =
          await storage.read(key) ??
          {
            'request_id': requestId(),
            'revision_id': definition['revision_id'],
            'child_id': int.parse(childId),
            'started_at': now.toUtc().toIso8601String(),
          };
      await storage.write(key, payload);
      final saved = await api.saveOperation(
        'custom-activities/start/',
        payload['request_id'] as String,
        json: payload,
      );
      await _clear(key);
      if (_alive &&
          !running.any((row) => row['id'] == saved['id']) &&
          saved['ended_at'] == null) {
        running = [saved, ...running];
      }
      return saved;
    } on ApiException catch (e) {
      if (!e.uncertain && e.status >= 400 && e.status < 500) await _clear(key);
      rethrow;
    } finally {
      busy = false;
      loading = false;
      _notify();
    }
  }

  Future<Map<String, dynamic>> finishDraft(Map<String, dynamic> row) async =>
      await storage.read('$scope:finish:${row['id']}') ??
      {
        'version': row['version'],
        'ended_at': now.toUtc().toIso8601String(),
        'notes': '',
        'answers': <String, dynamic>{},
      };

  Future<void> persistFinish(int id, Map<String, dynamic> draft) =>
      storage.write(
        '$scope:finish:$id',
        jsonDecode(jsonEncode(draft)) as Map<String, dynamic>,
      );

  Future<void> finish(int id, Map<String, dynamic> draft) async {
    if (busy) return;
    busy = true;
    ++_generation;
    _notify();
    try {
      final payload = Map<String, dynamic>.from(draft)..remove('submitted');
      await persistFinish(id, {...payload, 'submitted': true});
      final saved = await api.request(
        'custom-activities/entries/$id/finish/',
        json: payload,
      );
      await _clear('$scope:finish:$id');
      if (_alive) {
        running = running.where((row) => row['id'] != id).toList();
        history = [saved, ...history.where((row) => row['id'] != id)];
      }
    } on ApiException catch (e) {
      if (!e.uncertain && e.status >= 400 && e.status < 500) {
        await persistFinish(id, {...draft, 'submitted': false});
      }
      rethrow;
    } finally {
      busy = false;
      loading = false;
      _notify();
    }
  }

  Future<void> create(String path, Map<String, dynamic> payload) async {
    if (busy) return;
    busy = true;
    ++_generation;
    _notify();
    try {
      await api.request(path, json: payload);
    } finally {
      busy = false;
      _notify();
    }
    await load();
  }
}
