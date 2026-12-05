import 'dart:convert';
import '../../core/offline/offline_database.dart';
import 'package:flutter/foundation.dart';
import '../../core/network/babybuddy_api.dart';
import '../../core/network/care_records.dart';
import '../session/session_storage.dart';
import 'health_kind.dart';

class HealthCatalog extends ChangeNotifier {
  HealthCatalog(this.api, this.childId);
  final BabyBuddyApi api;
  final String childId;
  bool loading = false, ready = false, _alive = true;
  Object? error;
  Map<String, Map<String, dynamic>> resources = {}, latest = {};
  final Map<String, Object> failures = {};
  bool can(HealthKind kind, String action) =>
      resources[kind.resource]?['can_$action'] == true;
  void changed() {
    if (_alive) notifyListeners();
  }

  @override
  void dispose() {
    _alive = false;
    super.dispose();
  }

  Future<void> reload() async {
    if (loading) return;
    loading = true;
    error = null;
    changed();
    try {
      final catalog = await api.request('workspace/');
      resources = {
        for (final r in catalog['resources'] as List)
          '${r['kind']}': Map<String, dynamic>.from(r as Map),
      };
      ready = true;
      latest.removeWhere((key, _) => resources[key]?['can_view'] != true);
      failures.clear();
      await Future.wait(
        HealthKind.values.where((k) => k.isMetric && can(k, 'view')).map((
          kind,
        ) async {
          try {
            final data = await api.request(
              'workspace/resources/${kind.resource}/?child_id=$childId&page=1',
            );
            final rows = data['rows'] as List;
            if (rows.isEmpty) {
              latest.remove(kind.resource);
            } else {
              latest[kind.resource] = Map<String, dynamic>.from(
                rows.first as Map,
              );
            }
          } catch (e) {
            failures[kind.resource] = e;
          }
        }),
      );
    } catch (e) {
      error = e;
    } finally {
      loading = false;
      changed();
    }
  }
}

/// New records and individual edits keep independent drafts.
class HealthRecordStore extends ChangeNotifier {
  String? intentKey;
  HealthRecordStore(
    this.api,
    this.childId,
    this.kind, {
    this.recordId,
    this.recordTime,
    this.storage = const SessionStorage(),
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;
  final BabyBuddyApi api;
  final String childId;
  final HealthKind kind;
  final int? recordId;
  final DateTime? recordTime;
  final Map<String, dynamic> changes = {};
  Map<String, dynamic> original = {};
  String get recordPath =>
      'workspace/resources/${kind.resource}/${recordId == null ? "" : "$recordId/"}';
  final SessionStorage storage;
  final DateTime Function() clock;
  String get draftKey =>
      'health:${api.base}:${api.username}:$childId:${kind.resource}${recordId == null ? '' : ':edit:$recordId'}';
  Map<String, Map<String, dynamic>> fields = {};
  Map<String, dynamic> values = {};
  bool loading = false,
      saving = false,
      ready = false,
      canAdd = false,
      uncertain = false,
      _alive = true;
  Object? error;
  Future<void> _writes = Future.value();
  void changed() {
    if (_alive) notifyListeners();
  }

  @override
  void dispose() {
    _alive = false;
    super.dispose();
  }

  List<Map<String, dynamic>> options(String name) =>
      (fields[name]?['options'] as List? ?? [])
          .map((o) => Map<String, dynamic>.from(o as Map))
          .toList();
  String value(String name) => '${values[name] ?? ''}';
  Future<void> initialize() async {
    if (loading || saving) return;
    loading = true;
    error = null;
    changed();
    try {
      final form = await api.request(
        recordId == null
            ? 'workspace/forms/${kind.resource}/?child_id=$childId'
            : recordPath,
      );
      fields = {
        for (final field in form['fields'] as List)
          '${field['name']}': Map<String, dynamic>.from(field as Map),
      };
      if (recordId != null &&
          (form['id'] != recordId ||
              '${fields['child']?['value']}' != childId)) {
        throw const ApiException(404);
      }
      canAdd = form['can_change'] == true;
      if (!ready) {
        original = {
          for (final f in fields.values) f['name'] as String: f['value'],
        };
        final now = clock();
        values = {
          for (final field in fields.values)
            '${field['name']}': field['value'] ?? '',
        };
        // New records use the app/server clock; projected naive server times are not device times.
        if (recordId == null) {
          values[kind.timeField] = kind.hasTime
              ? now.toUtc().toIso8601String()
              : careDate(now.toLocal());
          if (kind == HealthKind.incident) values['intensity'] = '';
        } else if (kind.hasTime && recordTime != null) {
          values[kind.timeField] = recordTime!.toUtc().toIso8601String();
        }
        final saved = await storage.read(draftKey);
        if (saved != null) {
          intentKey = saved['operation_key'] as String?;
          final draft = Map<String, dynamic>.from(
            saved['values'] as Map? ?? {},
          );
          // Preserve a draft's numeric unit/value pair even if profile units changed.
          values.addAll(draft);
          if (recordId != null) {
            changes.addAll(draft);
            if (saved['original'] is Map) {
              original.addAll(
                Map<String, dynamic>.from(saved['original'] as Map),
              );
            }
          }
          uncertain = saved['uncertain'] == true;
        }
        values['child'] = childId;
        ready = true;
      }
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
      'values': Map<String, dynamic>.from(recordId == null ? values : changes),
      'uncertain': uncertain,
      if (recordId != null)
        'original': {for (final key in changes.keys) key: original[key]},
    };
    final next = _writes.then((_) => storage.write(draftKey, snapshot));
    _writes = next.catchError((Object e) {
      error = e;
      changed();
    });
    return next;
  }

  void update(String name, dynamic value) {
    if (saving || uncertain || !ready) return;
    values[name] = value;
    if (recordId != null) changes[name] = value;
    persist().catchError((Object _) {});
    changed();
  }

  bool get editNeedsRefresh =>
      recordId != null &&
      (uncertain ||
          (error is ApiException && (error as ApiException).status == 409));
  Future<void> discardEdit() async {
    if (saving || loading) return;
    try {
      await _writes;
      await storage.delete(draftKey);
      changes.clear();
      uncertain = false;
      ready = false;
      await initialize();
    } catch (e) {
      error = e;
      changed();
    }
  }

  Future<void> acknowledgeMissing() async {
    if (saving) return;
    uncertain = false;
    try {
      await persist();
    } catch (e) {
      uncertain = true;
      error = e;
    }
    changed();
  }

  bool get valid {
    if (!ready || !canAdd || loading || saving || uncertain) return false;
    if (!fields.containsKey(kind.field) ||
        !fields.containsKey(kind.timeField)) {
      return false;
    }
    for (final field in fields.values) {
      final name = field['name'] as String;
      final text = value(name).trim();
      if (field['required'] == true && text.isEmpty) return false;
      if (text.isNotEmpty && field['type'] == 'number') {
        final number = double.tryParse(text.replaceAll(',', '.'));
        if (number == null || !number.isFinite) return false;
        final min = double.tryParse('${field['min']}');
        final max = double.tryParse('${field['max']}');
        if ((min != null && number < min) || (max != null && number > max)) {
          return false;
        }
      }
      final choices = options(name);
      if (text.isNotEmpty &&
          choices.isNotEmpty &&
          !choices.any((o) => '${o['value']}' == text)) {
        return false;
      }
    }
    return true;
  }

  Future<bool> save() async {
    if (!valid) return false;
    saving = true;
    error = null;
    changed();
    var sent = false;
    try {
      await _writes;
      uncertain = true;
      await persist();
      final payload = <String, dynamic>{};
      if (recordId != null) {
        final fresh = await api.request(recordPath);
        final projected = (fresh['fields'] as List).cast<Map>();
        if (fresh['can_change'] != true ||
            fresh['id'] != recordId ||
            !projected.any(
              (f) => f['name'] == 'child' && '${f['value']}' == childId,
            )) {
          throw const ApiException(403);
        }
        for (final f in projected) {
          final name = f['name'] as String;
          final linkedUnit =
              name == 'unit' && changes.containsKey(kind.field) ||
              name == kind.field && changes.containsKey('unit');
          if ((changes.containsKey(name) || linkedUnit) &&
              f['value'] != original[name]) {
            throw const ApiException(409);
          }
          if (f['disabled'] != true) payload[name] = f['value'] ?? '';
          if (kind.hasTime &&
              name == kind.timeField &&
              recordTime != null &&
              f['value'] == original[name]) {
            payload[name] = recordTime!.toUtc().toIso8601String();
          }
        }
      }
      for (final field in fields.values) {
        final name = field['name'] as String;
        // Tags are not edited in this dedicated quick form. Omitting them preserves API defaults.
        if (field['disabled'] == true ||
            (recordId == null && name == 'tags') ||
            (recordId != null && !changes.containsKey(name))) {
          continue;
        }
        final text = value(name).trim();
        payload[name] = field['type'] == 'number'
            ? text.replaceAll(',', '.')
            : text;
      }
      payload['child'] = int.parse(childId);
      sent = true;
      if (api.offline != null) {
        intentKey ??= operationKey();
        await persist();
      }
      await api.saveOperation(
        recordPath,
        intentKey,
        form: {'values': jsonEncode(payload)},
      );
      // Keep pending on disk if deletion fails: never resurrect a confirmed draft as retryable.
      try {
        await storage.delete(draftKey);
      } catch (_) {
        /* Server confirmed the record. */
      }
      return true;
    } catch (e) {
      if (!sent || (e is ApiException && !e.uncertain)) {
        uncertain = false;
        try {
          await persist();
        } catch (_) {
          /* Retain original error. */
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

class HealthHistoryStore extends ChangeNotifier {
  HealthHistoryStore(
    this.api,
    this.childId,
    this.kind, {
    this.storage = const SessionStorage(),
  });
  final SessionStorage storage;
  final BabyBuddyApi api;
  final String childId;
  final HealthKind kind;
  bool loading = false, canAdd = false, _alive = true;
  Object? error, chartError;
  List<Map<String, dynamic>> rows = [];
  Map<String, dynamic>? figure;
  int page = 1, total = 0, pageSize = 1;
  void changed() {
    if (_alive) notifyListeners();
  }

  @override
  void dispose() {
    _alive = false;
    super.dispose();
  }

  Future<void> reload([int target = 1]) async {
    if (loading) return;
    loading = true;
    error = null;
    chartError = null;
    changed();
    try {
      final catalog = await api.request('workspace/');
      final resource = (catalog['resources'] as List)
          .where((r) => r['kind'] == kind.resource)
          .firstOrNull;
      canAdd = resource?['can_add'] == true;
      if (resource?['can_view'] != true) {
        rows = [];
        figure = null;
        throw const ApiException(403);
      }
      final data = await api.request(
        'workspace/resources/${kind.resource}/?child_id=$childId&page=$target',
      );
      rows = (data['rows'] as List)
          .map((r) => Map<String, dynamic>.from(r as Map))
          .toList();
      page = target;
      total = data['count'] as int;
      pageSize = data['page_size'] as int;
      if (kind.isMetric) {
        try {
          figure = await api.request(
            'reports/${kind.resource}/?child_id=$childId&reference=off',
          );
        } catch (e) {
          chartError = e;
        }
      }
    } catch (e) {
      error = e;
    } finally {
      loading = false;
      changed();
    }
  }
}
