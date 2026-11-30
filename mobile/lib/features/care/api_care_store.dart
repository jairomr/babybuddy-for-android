import 'dart:convert';
import 'dart:typed_data';
import 'dart:math';
import '../../core/network/babybuddy_api.dart';
import '../session/session_storage.dart';
import 'care_store.dart';
import '../reminders/reminder_service.dart';

const resourceKinds = {
  CareKind.feeding: 'feedings',
  CareKind.sleep: 'sleep',
  CareKind.tummyTime: 'tummy-times',
  CareKind.pumping: 'pumping',
  CareKind.diaper: 'changes',
  CareKind.note: 'notes',
  CareKind.medication: 'medication',
};
const foodValues = {
  Food.breastMilk: 'breast milk',
  Food.formula: 'formula',
  Food.fortifiedMilk: 'fortified breast milk',
  Food.solidFood: 'solid food',
};
const methodValues = {
  FeedingMethod.left: 'left breast',
  FeedingMethod.right: 'right breast',
  FeedingMethod.both: 'both breasts',
  FeedingMethod.bottle: 'bottle',
  FeedingMethod.parentFed: 'parent fed',
  FeedingMethod.selfFed: 'self fed',
};

CareKind? timerKind(String name) {
  final clean = name.trim().toLowerCase();
  final structured = RegExp(r'^.*-bbapp:([1-4])$').firstMatch(clean);
  if (structured != null) {
    return [
      CareKind.feeding,
      CareKind.sleep,
      CareKind.tummyTime,
      CareKind.pumping,
    ][int.parse(structured[1]!) - 1];
  }
  return switch (clean) {
    'feedings' || 'feeding' || 'babybuddy:feeding' => CareKind.feeding,
    'sleep' || 'babybuddy:sleep' => CareKind.sleep,
    'tummy-times' ||
    'tummy time' ||
    'babybuddy:tummytime' => CareKind.tummyTime,
    'pumping' || 'babybuddy:pumping' => CareKind.pumping,
    _ => null,
  };
}

class ApiCareStore extends CareStore {
  ApiCareStore(this.api, {this.storage = const SessionStorage()})
    : super(demo: false) {
    childId = '';
  }
  final BabyBuddyApi api;
  final SessionStorage storage;
  late final ReminderService reminders = ReminderService(api, storage: storage);
  final Map<String, String> _children = {};
  final List<CareEntry> _records = [];
  final Map<String, String?> _pictures = {};
  final Map<String, Future<Uint8List?>> _photoRequests = {};
  @override
  Future<Uint8List?>? childPhoto(String id) {
    final path = _pictures[id];
    if (path == null || path.isEmpty) return null;
    return _photoRequests.putIfAbsent(id, () => api.picture(path));
  }

  void _readChildren(Map<String, dynamic> dashboard) {
    _children.clear();
    _pictures.clear();
    _photoRequests.clear();
    for (final child in dashboard['children'] as List) {
      final id = '${child['id']}';
      _children[id] = child['name'] as String;
      _pictures[id] = child['picture'] as String?;
    }
  }

  final Map<CareKind, ({int id, DateTime start})> _active = {};
  bool _busy = false;
  bool hasMore = false;
  int _page = 1;
  Duration _offset = Duration.zero;
  final Set<String> _todayDoseIds = {};
  @override
  DateTime Function() get clock =>
      () => serverNow;
  @override
  List<ScheduledDose> dosesForDays(int days) => doses
      .where(
        (d) =>
            d.childId == childId && (days == 3 || _todayDoseIds.contains(d.id)),
      )
      .toList();
  final Map<String, Map<String, dynamic>> _confirmations = {};
  @override
  bool get isDemo => false;
  @override
  bool get busy => _busy;
  @override
  String get serverAddress => api.base.toString();
  @override
  Map<String, String> get childNames => _children;
  @override
  List<CareEntry> get entries => List.unmodifiable(_records);
  @override
  DateTime? startedAt(CareKind kind) => _active[kind]?.start;
  DateTime get serverNow => DateTime.now().add(_offset);
  String get _draftKey => 'drafts:$serverAddress:${api.username}';

  Future<T> _operation<T>(Future<T> Function() action) async {
    if (_busy) throw const ApiException(429);
    _busy = true;
    notifyListeners();
    try {
      return await action();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> initialize() async {
    final saved = await storage.read(_draftKey);
    final dashboard = await api.request('dashboard/');
    _readChildren(dashboard);
    childId = _children.containsKey(saved?['childId'])
        ? saved!['childId'] as String
        : (_children.keys.firstOrNull ?? '');
    if (saved != null) {
      final selected = childId;
      for (final child in _children.keys) {
        childId = child;
        for (final kind in CareKind.values) {
          final data =
              (saved['drafts'] as Map?)?['$child-${kind.name}'] as Map?;
          if (data == null) continue;
          final value = draft(kind);
          value.notes = data['notes'] as String? ?? '';
          value.amount = data['amount'] as String? ?? '';
          value.color = data['color'] as String? ?? '';
          value.wet = data['wet'] == true;
          value.solid = data['solid'] == true;
          value.food = Food.values
              .where((v) => v.name == data['food'])
              .firstOrNull;
          value.method = FeedingMethod.values
              .where((v) => v.name == data['method'])
              .firstOrNull;
        }
      }
      childId = selected;
      for (final item in (saved['confirmations'] as Map? ?? {}).entries) {
        _confirmations[item.key as String] = Map<String, dynamic>.from(
          item.value as Map,
        );
      }
    }
    await reload();
  }

  @override
  Future<void> persistDrafts() async {
    final selected = childId;
    final values = <String, dynamic>{};
    for (final child in _children.keys) {
      childId = child;
      for (final kind in CareKind.values) {
        final value = draft(kind);
        values['$child-${kind.name}'] = {
          'notes': value.notes,
          'amount': value.amount,
          'color': value.color,
          'wet': value.wet,
          'solid': value.solid,
          'food': value.food?.name,
          'method': value.method?.name,
        };
      }
    }
    childId = selected;
    await storage.write(_draftKey, {
      'childId': selected,
      'drafts': values,
      'confirmations': _confirmations,
    });
  }

  @override
  Future<void> reload() => _operation(_load);
  Future<void> _load() async {
    _readChildren(await api.request('dashboard/'));
    if (!_children.containsKey(childId)) {
      childId = _children.keys.firstOrNull ?? '';
    }
    if (childId.isEmpty) {
      _records.clear();
      doses.clear();
      _active.clear();
      await reminders.syncQuietly();
      return;
    }
    final history = await api.request(
      'workspace/history/?child_id=$childId&page=1',
    );
    final upcoming = await api.request(
      'upcoming/?child_id=$childId&dose_days=3',
    );
    final today = await api.request('upcoming/?child_id=$childId&dose_days=1');
    final active = <CareKind, ({int id, DateTime start})>{};
    var page = 1;
    while (true) {
      final timers = await api.request(
        'workspace/resources/timers/?child_id=$childId&page=$page',
      );
      for (final row in timers['rows'] as List) {
        if (row['active'] != true) continue;
        final kind = timerKind(row['name'] as String);
        if (kind == null || active.containsKey(kind)) continue;
        final status = await api.request(
          'workspace/timers/${row['id']}/status/',
        );
        if (status['active'] != true || status['can_convert'] != true) continue;
        active[kind] = (
          id: row['id'] as int,
          start: DateTime.parse(status['start_at'] as String).toLocal(),
        );
      }
      if (page * (timers['page_size'] as int) >= (timers['count'] as int)) {
        break;
      }
      page++;
    }
    _todayDoseIds
      ..clear()
      ..addAll((today['doses'] as List).map((d) => d['id'] as String));
    _records
      ..clear()
      ..addAll(_parseRecords(history));
    _page = 1;
    hasMore = (history['count'] as int) > (history['page_size'] as int);
    _active
      ..clear()
      ..addAll(active);
    _offset = DateTime.parse(
      upcoming['server_now'] as String,
    ).difference(DateTime.now());
    doses
      ..clear()
      ..addAll(
        (upcoming['doses'] as List).map(
          (d) => ScheduledDose(
            id: d['id'] as String,
            childId: childId,
            scheduledAt: DateTime.parse(d['at'] as String).toLocal(),
            title: d['title'] as String,
            detail: d['detail'] as String,
            treatmentId: d['treatment_id'] as int?,
            signature: d['signature'] as String,
            canConfirm: d['can_confirm'] == true,
            takenAt: d['taken_at'] == null
                ? null
                : DateTime.parse(d['taken_at'] as String).toLocal(),
          ),
        ),
      );
    await reminders.syncQuietly();
  }

  List<CareEntry> _parseRecords(Map<String, dynamic> data) =>
      (data['records'] as List).map((row) {
        final kind = resourceKinds.entries
            .where((e) => e.value == row['kind'])
            .firstOrNull
            ?.key;
        final at = DateTime.parse(row['at'] as String).toLocal();
        return CareEntry(
          childId: '${row['child_id']}',
          kind: kind ?? CareKind.note,
          time: at,
          serverLabel: row['label'] as String,
          webRecordId: row['edit_path'] == null ? null : row['id'] as String,
          notes: row['notes'] as String,
          tags: (row['tags'] as List? ?? []).cast<String>(),
          noteId: row['kind'] == 'notes'
              ? '${row['id']}'.split(':').last
              : null,
          details: (row['details'] as List)
              .map((d) => '${d['label']}: ${d['value']}')
              .toList(),
        );
      }).toList();

  Future<void> loadMore() => _operation(() async {
    final next = _page + 1;
    final result = await api.request(
      'workspace/history/?child_id=$childId&page=$next',
    );
    _records.addAll(_parseRecords(result));
    _page = next;
    hasMore = next * (result['page_size'] as int) < (result['count'] as int);
  });

  @override
  Future<void> selectChild(String id) => _operation(() async {
    if (!_children.containsKey(id)) throw ArgumentError.value(id);
    await persistDrafts();
    childId = id;
    _records.clear();
    doses.clear();
    _active.clear();
    await _load();
    await persistDrafts();
  });

  @override
  Future<void> start(CareKind kind) => _operation(() async {
    // Reconcile first: another client may already have started this timer.
    await _load();
    if (_active.containsKey(kind)) return;
    final result = await api.request(
      'workspace/resources/timers/',
      form: {
        'values': jsonEncode({
          'child': int.parse(childId),
          'name': resourceKinds[kind],
          'start': serverNow.toUtc().toIso8601String(),
        }),
      },
    );
    final status = await api.request(
      'workspace/timers/${result['id']}/status/',
    );
    _active[kind] = (
      id: result['id'] as int,
      start: DateTime.parse(status['start_at'] as String).toLocal(),
    );
  });

  @override
  Future<void> save(CareKind kind) => _operation(() async {
    final value = draft(kind);
    await persistDrafts();
    final timed = [
      CareKind.feeding,
      CareKind.sleep,
      CareKind.tummyTime,
      CareKind.pumping,
    ].contains(kind);
    final timer = _active[kind];
    if (timed && timer == null) throw const ApiException(409);
    final resource = resourceKinds[kind]!;
    final form = await api.request(
      'workspace/forms/$resource/?child_id=$childId${timer == null ? '' : '&timer_id=${timer.id}'}',
    );
    final values = <String, dynamic>{};
    // Keep backend defaults such as nap; send only actual form fields.
    for (final field in form['fields'] as List) {
      if (field['disabled'] != true && field['type'] != 'file') {
        values[field['name'] as String] = field['value'];
      }
    }
    values['child'] = int.parse(childId);
    values[kind == CareKind.note ? 'note' : 'notes'] = value.notes.trim();
    if (timed) {
      values['start'] = timer!.start.toUtc().toIso8601String();
      values['end'] = serverNow.toUtc().toIso8601String();
    } else {
      values['time'] = serverNow.toUtc().toIso8601String();
    }
    if (kind == CareKind.feeding || kind == CareKind.pumping) {
      values['amount'] = CareStore.parseAmount(value.amount) ?? '';
    }
    if (kind == CareKind.feeding) {
      if (value.food == null ||
          !CareStore.methodsFor(value.food!).contains(value.method)) {
        throw const ApiException(422);
      }
      values['type'] = foodValues[value.food];
      values['method'] = methodValues[value.method];
    }
    if (kind == CareKind.diaper) {
      values.addAll({
        'wet': value.wet,
        'solid': value.solid,
        'color': value.color,
      });
    }
    await api.request(
      'workspace/resources/$resource/',
      form: {
        'values': jsonEncode(values),
        if (timer != null) 'timer_id': '${timer.id}',
      },
    );
    await reminders.recordCare(
      childId,
      resource,
      DateTime.parse(values[timed ? 'end' : 'time'] as String),
      serverNow: serverNow,
    );
    clearDraft(kind);
    _active.remove(kind);
    await persistDrafts();
    // A successful save must not be presented as failed if the subsequent
    // read fails: that would invite duplicate submissions.
    try {
      await _load();
    } on ApiException {
      /* next refresh reconciles */
    }
  });

  static String _uuid() {
    final random = Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 15) | 64;
    bytes[8] = (bytes[8] & 63) | 128;
    final hex = bytes.map((v) => v.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  @override
  Future<void> confirmDose(
    ScheduledDose dose, {
    DateTime? actualTime,
    bool allowEarly = false,
  }) => _operation(() async {
    if (dose.childId != childId ||
        dose.treatmentId == null ||
        !dose.canConfirm ||
        dose.takenAt != null) {
      throw const ApiException(409);
    }
    if (actualTime != null && actualTime.isAfter(serverNow)) {
      throw const FormatException('Future time');
    }
    final payload = _confirmations.putIfAbsent(
      dose.id,
      () => {
        'scheduled_at': dose.scheduledAt.toUtc().toIso8601String(),
        'expected_signature': dose.signature,
        'request_key': _uuid(),
        'time_mode': actualTime == null ? 'now' : 'explicit',
        'taken_at': actualTime?.toUtc().toIso8601String(),
        'confirm_early': allowEarly,
      },
    );
    // Persist before sending so a retry after process death replays exactly
    // the same request, including the original time mode and UUID.
    await persistDrafts();
    Map<String, dynamic> result;
    try {
      result = await api.request(
        'treatments/${dose.treatmentId}/confirm/',
        json: payload,
      );
    } on ApiException catch (error) {
      if (!error.uncertain) {
        _confirmations.remove(dose.id);
        await persistDrafts();
      }
      rethrow;
    }
    dose.takenAt = DateTime.parse(result['taken_at'] as String).toLocal();
    _confirmations.remove(dose.id);
    await persistDrafts();
    try {
      await _load();
    } on ApiException {
      /* keep confirmed result */
    }
  });
}
