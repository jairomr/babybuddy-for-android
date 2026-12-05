import 'dart:convert';
import '../../core/offline/offline_database.dart';
import 'package:flutter/foundation.dart';
import '../../core/network/babybuddy_api.dart';
import '../session/session_storage.dart';

class BathStore extends ChangeNotifier {
  BathStore(
    this.api,
    this.childId, {
    this.storage = const SessionStorage(),
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;
  final BabyBuddyApi api;
  final String childId;
  final SessionStorage storage;
  final DateTime Function() clock;
  String get draftKey => 'bath:${api.base}:${api.username}:$childId';
  String notes = '';
  String? intentKey;
  DateTime? occurredAt, latestAt;
  Duration offset = Duration.zero;
  DateTime get now => clock().add(offset);
  bool loading = false,
      saving = false,
      supported = true,
      canAdd = false,
      canView = false,
      uncertain = false,
      _alive = true;
  Object? error;
  List<Map<String, dynamic>> rows = [];
  int page = 1, total = 0, pageSize = 1;
  Future<void> _writes = Future.value();
  void changed() {
    if (_alive) notifyListeners();
  }

  @override
  void dispose() {
    _alive = false;
    super.dispose();
  }

  Future<void> initialize() async {
    loading = true;
    error = null;
    changed();
    try {
      final catalog = await api.request('workspace/');
      final resources = (catalog['resources'] as List).cast<Map>();
      final bath = resources.where((r) => r['kind'] == 'baths').firstOrNull;
      supported = bath != null;
      canAdd = bath?['can_add'] == true;
      canView = bath?['can_view'] == true;
      final saved = await storage.read(draftKey);
      intentKey = saved?['operation_key'] as String?;
      notes = saved?['notes'] as String? ?? '';
      occurredAt = DateTime.tryParse(saved?['time'] as String? ?? '');
      uncertain = saved?['uncertain'] == true;
      if (canView) await _readHistory(1);
      occurredAt ??= now;
    } catch (e) {
      error = e;
    } finally {
      loading = false;
      changed();
    }
  }

  Future<void> _readHistory(int target) async {
    final results = await Future.wait([
      api.request('workspace/resources/baths/?child_id=$childId&page=$target'),
      api.request('baths/summary/?child_id=$childId'),
    ]);
    final summary = results[1];
    rows = (results[0]['rows'] as List)
        .map((r) => Map<String, dynamic>.from(r as Map))
        .toList();
    page = target;
    total = results[0]['count'] as int;
    pageSize = results[0]['page_size'] as int;
    latestAt = DateTime.tryParse(summary['latest_at'] as String? ?? '');
    offset = DateTime.parse(
      summary['server_now'] as String,
    ).difference(clock());
  }

  Future<void> history(int target) async {
    if (loading || saving || !canView) return;
    loading = true;
    error = null;
    changed();
    try {
      await _readHistory(target);
    } catch (e) {
      error = e;
    } finally {
      loading = false;
      changed();
    }
  }

  Future<void> persist() {
    final snapshot = {
      'operation_key': intentKey,
      'notes': notes,
      'time': occurredAt?.toUtc().toIso8601String(),
      'uncertain': uncertain,
    };
    final next = _writes.then((_) => storage.write(draftKey, snapshot));
    _writes = next.catchError((Object e) {
      error = e;
      changed();
    });
    return next;
  }

  void update({String? text, DateTime? time}) {
    if (saving || uncertain) return;
    notes = text ?? notes;
    occurredAt = time ?? occurredAt;
    persist().catchError((Object _) {});
    changed();
  }

  Future<void> acknowledgeMissing() async {
    uncertain = false;
    await persist();
    changed();
  }

  Future<bool> save() async {
    if (saving || loading || !canAdd || uncertain) return false;
    saving = true;
    error = null;
    changed();
    try {
      if (occurredAt == null || occurredAt!.isAfter(now)) {
        throw const ApiException(422);
      }
      await _writes;
      if (api.offline != null) intentKey ??= operationKey();
      // Persist the uncertain marker before sending: app termination must not invite a duplicate.
      uncertain = true;
      await persist();
      await api.saveOperation(
        'workspace/resources/baths/',
        intentKey,
        form: {
          'values': jsonEncode({
            'child': int.parse(childId),
            'time': occurredAt!.toUtc().toIso8601String(),
            'notes': notes.trim(),
          }),
        },
      );
      notes = '';
      intentKey = null;
      occurredAt = now;
      uncertain = false;
      try {
        await storage.delete(draftKey);
      } catch (_) {
        /* Confirmed save must not be offered again. */
      }
      if (canView) {
        try {
          await _readHistory(1);
        } catch (e) {
          error = e;
        }
      }
      return true;
    } catch (e) {
      if (e is ApiException && !e.uncertain) {
        uncertain = false;
        try {
          await persist();
        } catch (_) {
          /* Keep the original request error. */
        }
      }
      error = e;
      return false;
    } finally {
      saving = false;
      changed();
    }
  }
}
