import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import '../network/babybuddy_api.dart';
import 'offline_database.dart';
import 'offline_projection.dart';

/// Local persistence and delivery are separate from the HTTP transport.
class OfflineClient extends ChangeNotifier {
  OfflineClient(this.api, this.database, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now;
  final BabyBuddyApi api;
  final OfflineDatabase database;
  final DateTime Function() clock;
  bool disconnected = false;
  bool authenticationRequired = false;
  DateTime? lastSync;
  List<Map<String, dynamic>> pending = [];
  Future<void>? _flight;
  final String _owner = operationKey();
  bool _closed = false;

  Future<void> initialize() async {
    pending = await database.operations();
    authenticationRequired =
        (await database.snapshot(
          'offline-authentication',
        ))?['data']?['required'] ==
        true;
    final cached = await database.snapshot('dashboard/');
    lastSync = DateTime.tryParse(cached?['saved_at'] as String? ?? '');
  }

  void changed() {
    if (!_closed) notifyListeners();
  }

  Future<File?> cachedFile(String path) async {
    if (authenticationRequired) throw const ApiException(401);
    final cached = await database.snapshot('binary:$path');
    final location = (cached?['data'] as Map?)?['file'] as String?;
    if (location == null) return null;
    final file = File(location);
    return await file.exists() ? file : null;
  }

  Future<void> cacheFile(String path, File source) async {
    final root = Directory(
      p.join(p.dirname(database.db.path), 'offline-files'),
    );
    await root.create(recursive: true);
    final previous = await cachedFile(path);
    final copy = await source.copy(p.join(root.path, operationKey()));
    try {
      await database.cache('binary:$path', {'file': copy.path}, clock());
    } catch (_) {
      await copy.delete();
      rethrow;
    }
    if (previous != null && await previous.exists()) await previous.delete();
  }

  Future<void> rememberAuthentication() => database.cache(
    'offline-authentication',
    {'required': authenticationRequired},
    clock(),
  );

  Future<void> authenticated() async {
    authenticationRequired = false;
    await rememberAuthentication();
    await database.resumeAuthentication();
  }

  Future<void> shutdown() async {
    _closed = true;
    await _flight;
    await database.close();
    super.dispose();
  }

  Future<Map<String, dynamic>> pendingForm(int id) async {
    final operation = (await database.operations())
        .where((o) => o['id'] == id)
        .first;
    final match = RegExp(
      r'^workspace/resources/([^/]+)/(\d+/)?$',
    ).firstMatch(operation['path'] as String);
    if (match == null) throw const ApiException(460);
    final values = operationValues(operation);
    final path = match[2] == null
        ? 'workspace/forms/${match[1]}/?child_id=${values['child']}'
        : operation['path'] as String;
    final data = match[2] == null
        ? await read(path)
        : await api.requestDirect(path);
    if (match[2] != null) await database.cache(path, data, clock());
    final conflict = operation['state'] == 'conflict';
    return {
      ...data,
      '_offline_conflict': conflict,
      'fields': [
        for (final field in data['fields'] as List)
          {
            ...field as Map,
            if (conflict) '_offline_server_value': field['value'],
            if (values.containsKey(field['name']))
              'value': values[field['name']] is bool
                  ? values[field['name']]
                  : '${values[field['name']] ?? ''}',
          },
      ],
    };
  }

  Future<void> reviseRejected(
    int id,
    Map<String, dynamic> values, {
    String? expectedRevision,
  }) async {
    final operation = (await database.operations())
        .where((o) => o['id'] == id)
        .first;
    if (!['failed', 'conflict'].contains(operation['state'])) {
      throw const ApiException(409);
    }
    final payload = Map<String, dynamic>.from(operation['payload'] as Map);
    if (RegExp(r'/\d+/$').hasMatch(operation['path'] as String)) {
      final latest = await api.requestDirect(operation['path'] as String);
      if (expectedRevision == null || latest['revision'] != expectedRevision) {
        throw const ApiException(409);
      }
      final current = {
        for (final field in latest['fields'] as List)
          '${field['name']}': field['value'],
      };
      final base = payload['base_values'] as Map? ?? {};
      values = {
        for (final entry in values.entries)
          entry.key:
              '${entry.value ?? ''}' == '${base[entry.key] ?? ''}' &&
                  current.containsKey(entry.key)
              ? current[entry.key]
              : entry.value,
      };
      payload['revision'] = expectedRevision;
      payload['base_values'] = current;
      await database.cache(operation['path'] as String, latest, clock());
    }
    if (payload['form'] is Map) {
      payload['form'] = {
        ...payload['form'] as Map,
        'values': jsonEncode(values),
      };
    } else if (payload['fields'] is Map) {
      payload['fields'] = {
        ...payload['fields'] as Map,
        'values': [jsonEncode(values)],
      };
    } else {
      throw const ApiException(460);
    }
    await OfflineDatabase.retryBusy(
      () => database.db.update(
        'operations',
        {
          'operation_key': operationKey(),
          'payload': jsonEncode(payload),
          'state': 'pending',
          'error': null,
        },
        where: "scope=? AND id=? AND state IN ('failed','conflict')",
        whereArgs: [database.scope, id],
      ),
    );
    pending = await database.operations();
    changed();
    if (!disconnected) unawaited(synchronize().catchError((Object _) {}));
  }

  Future<void> dismissRejected(int id) async {
    final others = await database.operations();
    if (others.any((operation) {
      if (operation['id'] == id) {
        return false;
      }
      if ((operation['path'] as String).split('/').contains('-$id')) {
        return true;
      }
      final values = operationValues(operation);
      final payload = operation['payload'] as Map;
      final form = payload['form'] as Map? ?? {};
      return [
        'id',
        'timer_id',
        'preset_id',
        'revision_id',
        'child_id',
        'child',
      ].any((key) => '${values[key]}' == '-$id' || '${form[key]}' == '-$id');
    })) {
      throw const ApiException(409);
    }
    await OfflineDatabase.retryBusy(
      () => database.db.update(
        'operations',
        {'state': 'dismissed'},
        where: "scope=? AND id=? AND state IN ('failed','conflict')",
        whereArgs: [database.scope, id],
      ),
    );
    pending = await database.operations();
    changed();
  }

  static bool transient(ApiException error) =>
      error.status == 0 || error.status >= 500;

  Future<Map<String, dynamic>> read(String path) async {
    if (authenticationRequired) throw const ApiException(401);
    Map<String, dynamic>? data;
    final available = await database.snapshot(path);
    if (!disconnected &&
        !authenticationRequired &&
        !hasLocalReference(path) &&
        !(pending.isNotEmpty && available != null)) {
      try {
        data = await api.requestDirect(path);
        await database.cache(path, data, clock());
        if (path == 'dashboard/') lastSync = clock();
      } on ApiException catch (error) {
        if (error.status == 401) {
          authenticationRequired = true;
          await rememberAuthentication();
          changed();
          rethrow;
        }
        if (error.status == 403) {
          await database.db.delete(
            'snapshots',
            where: 'scope=? AND path=?',
            whereArgs: [database.scope, path],
          );
        }
        if (!transient(error)) rethrow;
        disconnected = true;
        changed();
      }
    }
    if (data == null) {
      var cached = await database.snapshot(path);
      // A local timer uses the normal form template; its times are supplied by
      // the care operation, not defaults from an old server response.
      if (cached == null && path.startsWith('workspace/forms/')) {
        final uri = Uri.parse(path);
        final query = {...uri.queryParameters}..remove('timer_id');
        cached = await database.snapshot(
          uri.replace(queryParameters: query).toString(),
        );
      }
      if (cached != null) {
        data = Map<String, dynamic>.from(cached['data'] as Map);
        data['_offline_cached_at'] = cached['saved_at'];
        final server = DateTime.tryParse(data['server_now'] as String? ?? '');
        if (server != null) {
          final elapsed = clock().difference(
            DateTime.parse(cached['saved_at'] as String),
          );
          data['server_now'] = server.add(elapsed).toUtc().toIso8601String();
          data['_estimated_clock'] = true;
        }
      }
    }
    pending = await database.operations();
    final cachedAt = DateTime.tryParse(
      data?['_offline_cached_at'] as String? ?? '',
    );
    final visible = cachedAt == null
        ? pending
        : (await database.operations(includeConfirmed: true)).where((
            operation,
          ) {
            if (operation['state'] == 'dismissed') return false;
            if (operation['state'] != 'confirmed') return true;
            final confirmed = DateTime.tryParse(
              operation['confirmed_at'] as String? ?? '',
            );
            return confirmed != null && confirmed.isAfter(cachedAt);
          }).toList();
    final projected = await projectOffline(
      path,
      data,
      visible,
      database,
      clock(),
    );
    if (projected == null) throw const ApiException(460);
    return projected;
  }

  Future<Map<String, dynamic>> write(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
    Map<String, List<String>>? fields,
    List<ApiUpload> files = const [],
    String fileField = 'attachments',
    String? intentKey,
  }) async {
    if (authenticationRequired) throw const ApiException(401);
    if (!supportsOfflineWrite(path)) {
      if (disconnected) throw const ApiException(460);
      return fields == null
          ? api.requestDirect(path, json: json, form: form)
          : api.multipartDirect(
              path,
              fields: fields,
              files: files,
              fileField: fileField,
            );
    }
    final detailPath = path.replaceFirst(RegExp(r'delete/$'), '');
    String? revision;
    Map<String, dynamic>? baseValues;
    if (RegExp(r'^workspace/resources/[^/]+/\d+/').hasMatch(path)) {
      final cached = await database.snapshot(detailPath);
      revision = (cached?['data'] as Map?)?['revision'] as String?;
      final data = cached?['data'] as Map?;
      baseValues = {
        for (final field in data?['fields'] as List? ?? [])
          '${field['name']}': field['value'],
      };
      if (revision == null) throw const ApiException(428);
    }
    if (RegExp(
          r'^children/\d+/diaper-inventory/(profile|stock)/$',
        ).hasMatch(path) &&
        (path.endsWith('/profile/') || json?['operation'] == 'set')) {
      final inventoryPath = path.replaceFirst(RegExp(r'(profile|stock)/$'), '');
      final cached = await database.snapshot(inventoryPath);
      revision = (cached?['data'] as Map?)?['revision'] as String?;
      if (revision == null) throw const ApiException(428);
    }
    final key = intentKey ?? operationKey();
    final existing = await database.findOperation(key);
    if (existing != null) {
      if (existing['path'] != path) throw const ApiException(409);
      if (!disconnected) unawaited(synchronize().catchError((Object _) {}));
      final current = await database.findOperation(key);
      if (current?['result'] != null) {
        return Map<String, dynamic>.from(current!['result'] as Map);
      }
      if ([
        'failed',
        'conflict',
        'authentication',
      ].contains(current?['state'])) {
        throw ApiException(current?['error'] as int? ?? 409);
      }
      return localOperationResult(existing, database);
    }
    final copies = <ApiUpload>[];
    if (files.isNotEmpty) {
      if (files.length > 20 ||
          files.fold<int>(0, (n, f) => n + f.size) > 90000000) {
        throw const ApiException(422);
      }
      final root = Directory(
        p.join(p.dirname(database.db.path), 'offline-files', key),
      );
      await root.create(recursive: true);
      try {
        for (var i = 0; i < files.length; i++) {
          final file = files[i];
          if (file.size <= 0 ||
              file.size > 10000000 ||
              await File(file.path).length() != file.size) {
            throw const ApiException(422);
          }
          final copy = await File(file.path).copy(p.join(root.path, '$i'));
          copies.add(
            ApiUpload(path: copy.path, name: file.name, size: file.size),
          );
        }
      } catch (_) {
        await root.delete(recursive: true);
        rethrow;
      }
    }
    final payload = <String, dynamic>{
      'json': ?json,
      'form': ?form,
      'fields': ?fields,
      'files': copies.map((f) => f.toJson()).toList(),
      'file_field': fileField,
      'revision': ?revision,
      'base_values': ?baseValues,
    };
    Map<String, dynamic> operation;
    try {
      operation = await database.enqueue(path, payload, clock(), key: key);
    } catch (_) {
      for (final copy in copies) {
        await File(copy.path).delete();
      }
      rethrow;
    }
    for (final (index, copy) in copies.indexed) {
      await database.cache('binary:/offline/$key/attachments/$index/', {
        'file': copy.path,
      }, clock());
    }
    pending = await database.operations();
    changed();
    if (!disconnected) unawaited(synchronize().catchError((Object _) {}));
    return localOperationResult(operation, database);
  }

  Future<void> synchronize({bool probe = false}) =>
      _flight ??= _synchronize(probe).whenComplete(() => _flight = null);

  Future<void> _synchronize(bool probe) async {
    if (_closed) return;
    try {
      if (probe) {
        final session = await api.requestDirect('session/');
        if (session['user_id'] != api.userId || session['username'] == null) {
          authenticationRequired = true;
          return;
        }
        api.csrf = session['csrf_token'] as String;
        authenticationRequired = false;
        disconnected = false;
        await database.resumeAuthentication();
      }
      if (disconnected || authenticationRequired) return;
      final deferred = <int>{};
      while (!_closed) {
        final operation = await database.claim(
          _owner,
          clock(),
          excluding: deferred,
        );
        if (operation == null) break;
        final id = operation['id'] as int;
        try {
          final path = await resolveLocalPath(
            operation['path'] as String,
            database,
          );
          final payload = await resolveLocalPayload(
            Map<String, dynamic>.from(operation['payload'] as Map),
            database,
          );
          final localEdit = RegExp(
            r'^workspace/resources/[^/]+/(-\d+)/',
          ).firstMatch(operation['path'] as String);
          if (localEdit != null) {
            final created = await database.resultFor(int.parse(localEdit[1]!));
            payload['revision'] = created?['revision'];
          }
          final fields = payload['fields'] as Map?;
          final key = operation['operation_key'] as String;
          final result = fields == null
              ? await api.requestDirect(
                  path,
                  json: (payload['json'] as Map?)?.cast<String, dynamic>(),
                  form: (payload['form'] as Map?)?.cast<String, String>(),
                  operationKey: key,
                  baseRevision: payload['revision'] as String?,
                )
              : await api.multipartDirect(
                  path,
                  fields: fields.map(
                    (k, v) => MapEntry(k as String, (v as List).cast<String>()),
                  ),
                  files: (payload['files'] as List)
                      .map(
                        (f) => ApiUpload.fromJson(
                          Map<String, dynamic>.from(f as Map),
                        ),
                      )
                      .toList(),
                  fileField: payload['file_field'] as String,
                  operationKey: key,
                  baseRevision: payload['revision'] as String?,
                );
          await database.finish(id, _owner, result: result);
        } on UnresolvedLocalReference {
          await database.finish(id, _owner, state: 'pending');
          deferred.add(id);
        } on ApiException catch (error) {
          if (transient(error)) {
            disconnected = true;
            await database.finish(
              id,
              _owner,
              state: 'pending',
              error: error.status,
            );
            break;
          }
          authenticationRequired = error.status == 401;
          await database.finish(
            id,
            _owner,
            state: authenticationRequired
                ? 'authentication'
                : error.status == 409
                ? 'conflict'
                : 'failed',
            error: error.status,
          );
          if (authenticationRequired) break;
        } catch (_) {
          // Delivery may already have committed; retain the same key for recovery.
          await database.finish(id, _owner, state: 'pending');
          rethrow;
        }
      }
    } on ApiException catch (error) {
      if ([401, 403].contains(error.status)) {
        authenticationRequired = true;
      } else if (transient(error)) {
        disconnected = true;
      } else {
        rethrow;
      }
    } finally {
      await rememberAuthentication();
      pending = await database.operations();
      changed();
    }
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}
