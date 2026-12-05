import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../core/network/babybuddy_api.dart';
import '../session/session_storage.dart';

class CountdownPreset {
  CountdownPreset.fromJson(Map<String, dynamic> data)
    : id = data['id'] as int,
      reason = data['reason'] as String,
      minutes = data['minutes'] as int,
      active = data['active'] as bool,
      version = data['version'] as int;
  final int id, minutes, version;
  final String reason;
  final bool active;
}

class CountdownActivity {
  CountdownActivity.fromJson(Map<String, dynamic> data)
    : id = data['id'] as int,
      reason = data['reason'] as String,
      childId = data['child_id'] as int,
      duration = data['duration_seconds'] as int,
      started = DateTime.parse(data['started_at'] as String).toLocal(),
      due = DateTime.parse(data['due_at'] as String).toLocal(),
      ended = data['ended_at'] == null
          ? null
          : DateTime.parse(data['ended_at'] as String).toLocal(),
      status = data['status'] as String,
      notes = data['notes'] as String,
      version = data['version'] as int,
      elapsed = data['elapsed_seconds'] as int;
  final int id, childId, duration, version, elapsed;
  final String reason, status, notes;
  final DateTime started, due;
  final DateTime? ended;
  int remaining(DateTime now) =>
      (due.difference(now).inMilliseconds / 1000).ceil().clamp(0, duration);
  double progress(DateTime now) =>
      duration <= 0 ? 1 : (1 - remaining(now) / duration).clamp(0, 1);
}

String countdownClock(int seconds) =>
    '${(seconds ~/ 3600).toString().padLeft(2, '0')}:'
    '${(seconds ~/ 60 % 60).toString().padLeft(2, '0')}:'
    '${(seconds % 60).toString().padLeft(2, '0')}';

class CountdownStore extends ChangeNotifier {
  CountdownStore(
    this.api, {
    required this.childId,
    required this.childName,
    this.storage = const SessionStorage(),
    this.onActivityChanged,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;
  final Future<void> Function(Map<String, dynamic>, DateTime)?
  onActivityChanged;
  final BabyBuddyApi api;
  final String childId, childName;
  final SessionStorage storage;
  final DateTime Function() clock;
  List<CountdownPreset> presets = [];
  List<CountdownActivity> items = [];
  int? _syncGeneration;
  String? _syncTarget;
  bool get syncing => _syncGeneration != null;
  int _generation = 0;
  bool busy = false,
      loaded = false,
      canStart = false,
      canChange = false,
      canCreatePreset = false,
      canEditPreset = false,
      completed = false;
  Object? error;
  int page = 1, total = 0;
  String filter = 'running';
  Duration _offset = Duration.zero;
  DateTime get now => clock().add(_offset);
  final Map<String, String> _pending = {};
  bool _alive = true;
  String get _key => 'countdown-starts:${api.base}:${api.username}:$childId';
  void _notify() {
    if (_alive) notifyListeners();
  }

  @override
  void dispose() {
    _alive = false;
    _generation++;
    super.dispose();
  }

  Future<void> initialize() async {
    try {
      final saved = await storage.read(_key);
      if (saved != null) _pending.addAll(Map<String, String>.from(saved));
      await refresh();
    } catch (e) {
      error = e;
      _notify();
      rethrow;
    }
  }

  Future<void> _operation(Future<void> Function() action) async {
    if (busy) throw const ApiException(429);
    _generation++;
    _syncGeneration = null;
    busy = true;
    error = null;
    _notify();
    try {
      await action();
    } catch (e) {
      error = e;
      rethrow;
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<void> refresh({String? status, int? nextPage}) async {
    if (!_alive || busy) return;
    final targetStatus = status ?? filter;
    final targetPage = nextPage ?? page;
    final target = '$targetStatus:$targetPage';
    if (syncing && _syncTarget == target) return;
    final generation = ++_generation;
    _syncGeneration = generation;
    _syncTarget = target;
    error = null;
    _notify();
    try {
      await _load(targetStatus, targetPage, generation: generation);
    } catch (e) {
      if (_alive && generation == _generation) {
        error = e;
        rethrow;
      }
    } finally {
      // Writes invalidate reads; they do not need to wait for this request.
      if (_syncGeneration == generation) _syncGeneration = null;
      _notify();
    }
  }

  Future<void> _load(String status, int nextPage, {int? generation}) async {
    bool current() =>
        _alive && (generation == null || generation == _generation);
    final data = await api.request(
      'countdowns/?child_id=$childId&status=$status&page=$nextPage',
    );
    if (!current()) return;
    final next = (data['items'] as List)
        .map((v) => CountdownActivity.fromJson(v as Map<String, dynamic>))
        .toList();
    // A disappearing row alone does not prove completion: another caregiver
    // may have cancelled it. Confirm terminal status with the server.
    if (filter == 'running' && status == 'running' && nextPage == page) {
      for (final old in items.where((v) => !next.any((n) => n.id == v.id))) {
        try {
          final detail = await api.request('countdowns/${old.id}/');
          if (!current()) return;
          if (detail['status'] == 'completed') completed = true;
          await onActivityChanged?.call(detail, now);
        } on ApiException {
          /* listing still provides authoritative current rows */
        }
      }
    }
    if (!current()) return;
    items = next;
    presets = (data['presets'] as List)
        .map((v) => CountdownPreset.fromJson(v as Map<String, dynamic>))
        .toList();
    canStart = data['can_start'] == true;
    canChange = data['can_change'] == true;
    canCreatePreset = data['can_create_preset'] == true;
    canEditPreset = data['can_edit_preset'] == true;
    total = data['total'] as int;
    page = nextPage;
    filter = status;
    _offset = DateTime.parse(data['server_now'] as String).difference(clock());
    loaded = true;
  }

  static String _uuid() {
    final random = Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 15) | 64;
    bytes[8] = (bytes[8] & 63) | 128;
    final hex = bytes.map((v) => v.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  Future<void> _reloadAfterWrite(String status) async {
    try {
      await _load(status, 1);
    } catch (e) {
      error = e;
    }
  }

  Future<void> start(CountdownPreset preset) => _operation(() async {
    if (!canStart || !preset.active) throw const ApiException(403);
    final key = '${preset.id}';
    final requestId = _pending.putIfAbsent(key, _uuid);
    await storage.write(_key, _pending);
    Map<String, dynamic> result;
    try {
      result = await api.saveOperation(
        'countdowns/start/',
        requestId,
        json: {
          'preset_id': preset.id,
          'child_id': int.parse(childId),
          'request_id': requestId,
          if (api.offline != null) 'started_at': now.toUtc().toIso8601String(),
        },
      );
    } on ApiException catch (e) {
      if (!e.uncertain) {
        _pending.remove(key);
        await storage.write(_key, _pending);
      }
      rethrow;
    }
    await onActivityChanged?.call(result, now);
    final activity = CountdownActivity.fromJson(result);
    _pending.remove(key);
    // Keep successful result visible even if storage or refresh later fails.
    items = [
      activity,
      ...items.where((v) => v.id != activity.id && v.status == 'running'),
    ];
    filter = activity.status == 'running' ? 'running' : 'history';
    if (activity.status == 'completed') completed = true;
    page = 1;
    try {
      await storage.write(_key, _pending);
    } catch (e) {
      error = e;
    }
    await _reloadAfterWrite(filter);
  });
  Future<void> savePreset({
    CountdownPreset? preset,
    required String reason,
    required int minutes,
    required bool active,
  }) => _operation(() async {
    if (reason.trim().isEmpty ||
        reason.trim().length > 255 ||
        minutes < 1 ||
        minutes > 1440) {
      throw const ApiException(422);
    }
    await api.request(
      'countdown-presets/${preset == null ? '' : '${preset.id}/'}',
      json: {
        'reason': reason.trim(),
        'minutes': minutes,
        'active': active,
        'version': preset?.version,
      },
    );
    await _reloadAfterWrite(filter);
  });
  Future<void> cancel(CountdownActivity item) => _operation(() async {
    final result = await api.request(
      'countdowns/${item.id}/cancel/',
      json: {
        if (api.offline != null) 'cancelled_at': now.toUtc().toIso8601String(),
      },
    );
    await onActivityChanged?.call(result, now);
    items = items.where((v) => v.id != item.id).toList();
    if (result['status'] == 'completed') completed = true;
    await _reloadAfterWrite(filter);
  });
  Future<void> saveNotes(CountdownActivity item, String notes) => _operation(
    () async {
      final result = await api.request(
        'countdowns/${item.id}/notes/',
        json: {'notes': notes, 'version': item.version},
      );
      items = items
          .map((v) => v.id == item.id ? CountdownActivity.fromJson(result) : v)
          .toList();
      await _reloadAfterWrite(filter);
    },
  );
}
