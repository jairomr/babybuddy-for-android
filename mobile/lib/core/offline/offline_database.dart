import 'dart:convert';
import 'dart:math';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

String operationKey() {
  final random = Random.secure();
  final bytes = List.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 15) | 64;
  bytes[8] = (bytes[8] & 63) | 128;
  final value = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${value.substring(0, 8)}-${value.substring(8, 12)}-${value.substring(12, 16)}-${value.substring(16, 20)}-${value.substring(20)}';
}

class OfflineDatabase {
  OfflineDatabase(this.db, this.scope);
  final Database db;
  final String scope;

  static Future<T> retryBusy<T>(Future<T> Function() action) async {
    for (var attempt = 0; ; attempt++) {
      try {
        return await action();
      } on DatabaseException catch (error) {
        final code = (error.getResultCode() ?? 0) & 255;
        if (attempt >= 19 || (code != 5 && code != 6)) rethrow;
        // Yield to the FFI worker so the other connection can commit. A long
        // native busy timeout blocks that same worker and cannot release it.
        await Future<void>.delayed(Duration(milliseconds: 20 * (attempt + 1)));
      }
    }
  }

  static Future<OfflineDatabase> open(String scope, {String? path}) async {
    sqfliteFfiInit();
    path ??= p.join(
      (await getApplicationSupportDirectory()).path,
      'offline-care.sqlite',
    );
    final db = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        singleInstance: false,
        onConfigure: (db) async {
          await db.execute('PRAGMA busy_timeout=100');
          await db.execute('PRAGMA journal_mode=WAL');
          await db.execute('PRAGMA synchronous=FULL');
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute(
              'ALTER TABLE operations ADD COLUMN confirmed_at TEXT',
            );
          }
        },
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE snapshots (scope TEXT NOT NULL, path TEXT NOT NULL, body TEXT NOT NULL, saved_at TEXT NOT NULL, PRIMARY KEY(scope, path))',
          );
          await db.execute(
            'CREATE TABLE operations (id INTEGER PRIMARY KEY AUTOINCREMENT, scope TEXT NOT NULL, operation_key TEXT NOT NULL UNIQUE, path TEXT NOT NULL, payload TEXT NOT NULL, state TEXT NOT NULL, created_at TEXT NOT NULL, lease_until TEXT, owner TEXT, result TEXT, error INTEGER, confirmed_at TEXT)',
          );
          await db.execute(
            'CREATE INDEX pending_scope ON operations(scope, state, id)',
          );
        },
      ),
    );
    return OfflineDatabase(db, scope);
  }

  Future<Map<String, dynamic>?> snapshot(String path) async {
    final rows = await db.query(
      'snapshots',
      where: 'scope=? AND path=?',
      whereArgs: [scope, path],
    );
    if (rows.isEmpty) return null;
    return {
      'data': jsonDecode(rows.first['body'] as String),
      'saved_at': rows.first['saved_at'],
    };
  }

  Future<void> cache(
    String path,
    Map<String, dynamic> value,
    DateTime now,
  ) async {
    await retryBusy(
      () => db.insert('snapshots', {
        'scope': scope,
        'path': path,
        'body': jsonEncode(value),
        'saved_at': now.toUtc().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace),
    );
  }

  Future<List<Map<String, dynamic>>> operations({
    bool includeConfirmed = false,
  }) async {
    final rows = await db.query(
      'operations',
      where:
          'scope=?${includeConfirmed ? '' : " AND state NOT IN ('confirmed','dismissed')"}',
      whereArgs: [scope],
      orderBy: 'id',
    );
    return rows.map(decode).toList();
  }

  static Map<String, dynamic> decode(Map<String, Object?> row) => {
    ...row,
    'payload': jsonDecode(row['payload'] as String),
    if (row['result'] != null) 'result': jsonDecode(row['result'] as String),
  };

  Future<Map<String, dynamic>> enqueue(
    String path,
    Map<String, dynamic> payload,
    DateTime now, {
    String? key,
  }) => retryBusy(
    () => db.transaction((txn) async {
      if (key != null) {
        final existing = await txn.query(
          'operations',
          where: 'scope=? AND operation_key=?',
          whereArgs: [scope, key],
        );
        if (existing.isNotEmpty) return decode(existing.first);
      }
      final row = <String, Object?>{
        'scope': scope,
        'operation_key': key ?? operationKey(),
        'path': path,
        'payload': jsonEncode(payload),
        'state': 'pending',
        'created_at': now.toUtc().toIso8601String(),
      };
      final id = await txn.insert('operations', row);
      return decode({...row, 'id': id});
    }),
  );

  Future<Map<String, dynamic>?> findOperation(String key) async {
    final rows = await db.query(
      'operations',
      where: 'scope=? AND operation_key=?',
      whereArgs: [scope, key],
    );
    return rows.isEmpty ? null : decode(rows.first);
  }

  Future<Map<String, dynamic>?> claim(
    String owner,
    DateTime now, {
    Set<int> excluding = const {},
  }) => retryBusy(
    () => db.transaction((txn) async {
      final rows = await txn.query(
        'operations',
        where:
            "scope=? AND (state='pending' OR (state='sending' AND lease_until<?))${excluding.isEmpty ? '' : ' AND id NOT IN (${List.filled(excluding.length, '?').join(',')})'}",
        whereArgs: [scope, now.toUtc().toIso8601String(), ...excluding],
        orderBy: 'id',
        limit: 1,
      );
      if (rows.isEmpty) return null;
      final row = rows.first;
      await txn.update(
        'operations',
        {
          'state': 'sending',
          'owner': owner,
          'lease_until': now
              .add(const Duration(minutes: 15))
              .toUtc()
              .toIso8601String(),
        },
        where: 'id=?',
        whereArgs: [row['id']],
      );
      return decode(row);
    }),
  );

  Future<void> finish(
    int id,
    String owner, {
    Map<String, dynamic>? result,
    int? error,
    String state = 'confirmed',
  }) async {
    await retryBusy(
      () => db.update(
        'operations',
        {
          'state': state,
          'confirmed_at': state == 'confirmed'
              ? DateTime.now().toUtc().toIso8601String()
              : null,
          'result': result == null ? null : jsonEncode(result),
          'error': error,
          'lease_until': null,
          'owner': null,
        },
        where: 'scope=? AND id=? AND owner=?',
        whereArgs: [scope, id, owner],
      ),
    );
  }

  Future<void> resumeAuthentication() async {
    await retryBusy(
      () => db.update(
        'operations',
        {'state': 'pending', 'error': null},
        where: "scope=? AND state='authentication'",
        whereArgs: [scope],
      ),
    );
  }

  Future<Map<String, dynamic>?> resultFor(int localId) async {
    final rows = await db.query(
      'operations',
      where: "scope=? AND id=? AND state='confirmed'",
      whereArgs: [scope, -localId],
    );
    if (rows.isEmpty) return null;
    return jsonDecode(rows.first['result'] as String) as Map<String, dynamic>;
  }

  Future<void> close() => db.close();
}
