import '../feeding/feeding_options.dart';
import 'dart:convert';
import 'dart:async';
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
  ApiCareStore(
    this.api, {
    this.storage = const SessionStorage(),
    DateTime Function()? deviceClock,
  }) : _deviceClock = deviceClock ?? DateTime.now;
  final BabyBuddyApi api;
  final SessionStorage storage;
  final DateTime Function() _deviceClock;
  late final ReminderService reminders = ReminderService(api, storage: storage);
  final Map<String, String> _children = {};
  final List<CareEntry> _records = [];
  final Map<String, String?> _pictures = {};
  final Map<String, DateTime> _birthDates = {};
  @override
  DateTime? childBirthDate(String id) => _birthDates[id];
  final Map<String, Future<Uint8List?>> _photoRequests = {};
  @override
  Future<Uint8List?>? childPhoto(String id) {
    final path = _pictures[id];
    if (path == null || path.isEmpty) return null;
    return _photoRequests.putIfAbsent(id, () => api.picture(path));
  }

  Future<void> _readChildren(
    Map<String, dynamic> dashboard, {
    bool Function()? current,
    DateTime? serverNow,
  }) async {
    await reminders.updateProfiles(
      dashboard['children'] as List,
      serverNow:
          serverNow ??
          DateTime.tryParse(dashboard['server_now'] as String? ?? ''),
      refreshRecords: true,
    );
    if (current != null && !current()) return;
    _children.clear();
    _pictures.clear();
    _birthDates.clear();
    _photoRequests.clear();
    for (final child in dashboard['children'] as List) {
      final id = '${child['id']}';
      _children[id] = child['name'] as String;
      _pictures[id] = child['picture'] as String?;
      final birth = DateTime.tryParse(child['birth_date'] as String? ?? '');
      if (birth != null) _birthDates[id] = birth;
    }
  }

  final Map<CareKind, ({int id, DateTime start})> _active = {};
  bool _busy = false;
  int _generation = 0;
  Future<void>? _refresh;
  bool hasMore = false;
  int _page = 1;
  int dataRevision = 0;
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
  final Map<String, Map<String, dynamic>> _skips = {};
  @override
  bool get busy => _busy;
  @override
  bool get hasPendingWrites => api.offline?.pending.isNotEmpty == true;
  @override
  String get serverAddress => api.base.toString();
  @override
  Map<String, String> get childNames => _children;
  @override
  List<CareEntry> get entries => List.unmodifiable(_records);
  @override
  DateTime? startedAt(CareKind kind) => _active[kind]?.start;
  DateTime get serverNow => _deviceClock().add(_offset);
  String get _draftKey => 'drafts:$serverAddress:${api.username}';

  Future<T> _operation<T>(Future<T> Function() action) async {
    if (_busy) throw const ApiException(429);
    _generation++;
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
    api.offline?.addListener(_offlineChanged);
    final saved = await storage.read(_draftKey);
    final dashboard = await api.request('dashboard/');
    await _readChildren(dashboard);
    childId = _children.containsKey(saved?['childId'])
        ? saved!['childId'] as String
        : (_children.keys.firstOrNull ?? '');
    if (saved != null) {
      final selected = childId;
      for (final child in _children.keys) {
        childId = child;
        for (final slot in [
          for (final kind in CareKind.values)
            (key: kind.name, value: draft(kind)),
          (key: 'quick-food', value: foodDraft()),
        ]) {
          final data = (saved['drafts'] as Map?)?['$child-${slot.key}'] as Map?;
          if (data == null) continue;
          final value = slot.value;
          value.operationKey = data['operation_key'] as String?;
          value.stoppedAt = DateTime.tryParse(
            data['stoppedAt'] as String? ?? '',
          );
          value.stoppedTimerStart = DateTime.tryParse(
            data['stoppedTimerStart'] as String? ?? '',
          );
          value.notes = data['notes'] as String? ?? '';
          value.tags = data['tags'] as String? ?? '';
          value.amount = data['amount'] as String? ?? '';
          value.amountUnit = data['amount_unit'] as String?;
          value.lastBreast = data['last_breast'] as String?;
          value.simultaneousPumping = data['simultaneous_pumping'] == true;
          value.pumpingSide = data['pumping_side'] as String?;
          value.pumpingMethod = data['pumping_method'] as String?;
          value.pumpingAmountMl = data['pumping_amount_ml'] as String? ?? '';
          value.portions.addAll(
            (data['food_entries'] as List? ?? []).map(
              (p) => FoodPortion.fromJson(p as Map),
            ),
          );
          value.color = data['color'] as String? ?? '';
          value.wet = data['wet'] == true;
          value.solid = data['solid'] == true;
          value.rashCream = data['rash_cream'] == true;
          value.rashSeverity = data['rash_severity'] as String? ?? '';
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
    for (final item in (saved?['skips'] as Map? ?? {}).entries) {
      _skips[item.key as String] = Map<String, dynamic>.from(item.value as Map);
    }
    await reload();
  }

  void _offlineChanged() {
    notifyListeners();
    final local = api.offline;
    if (local != null &&
        local.pending.isEmpty &&
        !local.disconnected &&
        !local.authenticationRequired &&
        !_busy &&
        _refresh == null) {
      unawaited(reload().catchError((Object _) {}));
    }
  }

  @override
  void dispose() {
    api.offline?.removeListener(_offlineChanged);
    super.dispose();
  }

  Future<void> prepareOffline() async {
    final local = api.offline;
    if (local == null || local.disconnected) return;
    final now = DateTime.now();
    final paths = <String>['workspace/', 'custom-activities/'];
    for (final child in _children.keys) {
      paths.addAll([
        'workspace/history/?child_id=$child&page=1',
        'calendar/?year=${now.year}&month=${now.month}&child_id=$child',
        'countdowns/?child_id=$child&status=running&page=1',
        'children/$child/diaper-inventory/',
        'upcoming/?child_id=$child&dose_days=3',
        'upcoming/?child_id=$child&dose_days=1',
        'workspace/resources/timers/?child_id=$child&page=1',
        for (final resource in [
          ...resourceKinds.values,
          'baths',
          'events',
          'weight',
          'height',
          'head-circumference',
          'bmi',
          'temperature',
          'incidents',
          'medication',
        ])
          'workspace/forms/$resource/?child_id=$child',
      ]);
    }
    for (final path in paths) {
      if (local.disconnected) break;
      try {
        await api.request(path);
      } on ApiException {
        /* A permission can exclude a resource. */
      }
    }
  }

  @override
  Future<void> persistDrafts() async {
    final selected = childId;
    final values = <String, dynamic>{};
    for (final child in _children.keys) {
      childId = child;
      for (final slot in [
        for (final kind in CareKind.values)
          (key: kind.name, value: draft(kind)),
        (key: 'quick-food', value: foodDraft()),
      ]) {
        final value = slot.value;
        values['$child-${slot.key}'] = {
          'operation_key': value.operationKey,
          'stoppedAt': value.stoppedAt?.toIso8601String(),
          'stoppedTimerStart': value.stoppedTimerStart?.toIso8601String(),
          'notes': value.notes,
          'tags': value.tags,
          'amount': value.amount,
          'amount_unit': value.amountUnit,
          'food_entries': value.portions.map((p) => p.toJson()).toList(),
          'color': value.color,
          'wet': value.wet,
          'solid': value.solid,
          'rash_cream': value.rashCream,
          'rash_severity': value.rashSeverity,
          'food': value.food?.name,
          'method': value.method?.name,
          'last_breast': value.lastBreast,
          'simultaneous_pumping': value.simultaneousPumping,
          'pumping_side': value.pumpingSide,
          'pumping_method': value.pumpingMethod,
          'pumping_amount_ml': value.pumpingAmountMl,
        };
      }
    }
    childId = selected;
    await storage.write(_draftKey, {
      'childId': selected,
      'drafts': values,
      'confirmations': _confirmations,
      'skips': _skips,
    });
  }

  @override
  Future<void> reload() {
    if (_busy) return Future.error(const ApiException(429));
    return _refresh ??= _load().whenComplete(() {
      _refresh = null;
      notifyListeners();
    });
  }

  Future<void> _load() async {
    final generation = _generation;
    bool current() => generation == _generation;
    final dashboard = await api.request('dashboard/');
    final dashboardReceivedAt = DateTime.now();
    final dashboardNow = DateTime.tryParse(
      dashboard['server_now'] as String? ?? '',
    );
    if (!current()) return;
    final ids = (dashboard['children'] as List).map((row) => '${row['id']}');
    final selected = ids.contains(childId) ? childId : (ids.firstOrNull ?? '');
    if (selected.isEmpty) {
      await _readChildren(dashboard, current: current);
      if (!current()) return;
      childId = selected;
      _records.clear();
      doses.clear();
      _active.clear();
      dataRevision++;
      await reminders.syncQuietly();
      return;
    }
    final history = await api.request(
      'workspace/history/?child_id=$selected&page=1',
    );
    final upcoming = await api.request(
      'upcoming/?child_id=$selected&dose_days=3',
    );
    // Sample before subsequent requests: their latency is not clock skew.
    final serverOffset = DateTime.parse(
      upcoming['server_now'] as String,
    ).difference(_deviceClock());
    final today = await api.request('upcoming/?child_id=$selected&dose_days=1');
    final active = <CareKind, ({int id, DateTime start})>{};
    var page = 1;
    while (true) {
      final timers = await api.request(
        'workspace/resources/timers/?child_id=$selected&page=$page',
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
    if (!current()) return;
    await _readChildren(
      dashboard,
      current: current,
      serverNow: dashboardNow?.add(
        DateTime.now().difference(dashboardReceivedAt),
      ),
    );
    if (!current()) return;
    childId = selected;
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
    dataRevision++;
    _offset = serverOffset;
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
            canSkip: d['can_skip'] == true,
            asNeeded: d['as_needed'] == true,
            unscheduled: d['unscheduled'] == true,
            skippedAt: d['skipped_at'] == null
                ? null
                : DateTime.parse(d['skipped_at'] as String).toLocal(),
            takenAt: d['taken_at'] == null
                ? null
                : DateTime.parse(d['taken_at'] as String).toLocal(),
            pending: d['_pending'] == true,
          ),
        ),
      );
    await reminders.syncQuietly();
  }

  List<CareEntry> _parseRecords(
    Map<String, dynamic> data,
  ) => (data['records'] as List).map((row) {
    final localValues = row['_values'] as Map?;
    final kind = resourceKinds.entries
        .where((e) => e.value == row['kind'])
        .firstOrNull
        ?.key;
    final at = DateTime.parse(row['at'] as String).toLocal();
    return CareEntry(
      childId: '${row['child_id']}',
      kind: kind ?? CareKind.note,
      resource: row['kind'] as String,
      time: at,
      serverLabel: row['label'] == row['kind'] ? null : row['label'] as String,
      wet: localValues?['wet'] == true,
      solid: localValues?['solid'] == true,
      color: localValues?['color'] as String? ?? '',
      amount: localValues?['amount'] == null
          ? null
          : double.tryParse('${localValues!['amount']}'),
      food: foodValues.entries
          .where((e) => e.value == localValues?['type'])
          .firstOrNull
          ?.key,
      method: methodValues.entries
          .where((e) => e.value == localValues?['method'])
          .firstOrNull
          ?.key,
      durationSeconds: row['duration_seconds'] as int? ?? 0,
      editPath: row['edit_path'] as String?,
      webRecordId: row['edit_path'] == null ? null : row['id'] as String,
      notes: row['notes'] as String,
      tags: (row['tags'] as List? ?? []).cast<String>(),
      noteId: row['kind'] == 'notes' ? '${row['id']}'.split(':').last : null,
      details: (row['details'] as List)
          .map((d) => '${d['label']}: ${d['value']}')
          .toList(),
      pending: row['_pending'] == true,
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
  Future<FeedingOptions> feedingOptions() async => FeedingOptions.fromForm(
    await api.request('workspace/forms/feedings/?child_id=$childId'),
  );

  @override
  Future<List<Map>> diaperTags() async {
    final form = await api.request(
      'workspace/forms/changes/?child_id=$childId',
    );
    final field = (form['fields'] as List)
        .cast<Map>()
        .where((field) => field['name'] == 'tags' && field['disabled'] != true)
        .firstOrNull;
    return (field?['suggestions'] as List? ?? []).cast<Map>();
  }

  @override
  Future<void> save(CareKind kind) => _save(kind);
  @override
  Future<void> saveFood() => _save(CareKind.feeding, quickFood: true);
  Future<void> _save(
    CareKind kind, {
    bool quickFood = false,
  }) => _operation(() async {
    final value = quickFood ? foodDraft() : draft(kind);
    if (api.offline != null) value.operationKey ??= _uuid();
    if (quickFood &&
        (value.food != Food.solidFood ||
            ![
              FeedingMethod.parentFed,
              FeedingMethod.selfFed,
            ].contains(value.method))) {
      throw const ApiException(422);
    }
    await persistDrafts();
    final timed =
        !quickFood &&
        [
          CareKind.feeding,
          CareKind.sleep,
          CareKind.tummyTime,
          CareKind.pumping,
        ].contains(kind);
    final timer = quickFood ? null : _active[kind];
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
      final stopped =
          value.stoppedTimerStart?.isAtSameMomentAs(timer.start) == true
          ? value.stoppedAt
          : null;
      final end =
          stopped != null &&
              !stopped.isBefore(timer.start) &&
              !stopped.isAfter(serverNow)
          ? stopped
          : serverNow;
      values['end'] = end.toUtc().toIso8601String();
    } else if (quickFood) {
      final now = serverNow.toUtc().toIso8601String();
      values['start'] = now;
      values['end'] = now;
    } else {
      values['time'] = serverNow.toUtc().toIso8601String();
    }
    final feedingSettings = kind == CareKind.feeding
        ? FeedingOptions.fromForm(form)
        : null;
    if (kind == CareKind.feeding || kind == CareKind.pumping) {
      final hiddenAmount =
          feedingSettings?.supported == true &&
          [Food.breastMilk, Food.solidFood].contains(value.food);
      values['amount'] = hiddenAmount
          ? ''
          : CareStore.parseAmount(value.amount) ?? '';
    }
    if (kind == CareKind.feeding) {
      if (value.food == null ||
          !CareStore.methodsFor(value.food!).contains(value.method)) {
        throw const ApiException(422);
      }
      values['type'] = foodValues[value.food];
      values['method'] = methodValues[value.method];
      final lastBreast = value.method == FeedingMethod.both
          ? value.lastBreast
          : null;
      if (lastBreast != null && !['left', 'right'].contains(lastBreast)) {
        throw const ApiException(422);
      }
      if (values.containsKey('last_breast')) {
        values['last_breast'] = lastBreast ?? '';
      } else if (lastBreast != null) {
        throw const ApiException(501);
      }
      final options = feedingSettings!;
      final expression = value.breastfeeding && value.simultaneousPumping;
      if (expression && !options.simultaneousPumping) {
        throw const ApiException(501);
      }
      if (options.simultaneousPumping) {
        final amount = expression
            ? CareStore.parseAmount(value.pumpingAmountMl)
            : null;
        if (expression &&
            (!['left', 'right'].contains(value.pumpingSide) ||
                !['active', 'passive'].contains(value.pumpingMethod) ||
                amount == null ||
                amount <= 0 ||
                (value.method == FeedingMethod.left &&
                    value.pumpingSide == 'left') ||
                (value.method == FeedingMethod.right &&
                    value.pumpingSide == 'right'))) {
          throw const ApiException(422);
        }
        values['simultaneous_pumping'] = expression;
        values['pumping_side'] = expression ? value.pumpingSide : '';
        values['pumping_method'] = expression ? value.pumpingMethod : '';
        values['pumping_amount_ml'] = expression ? amount : '';
      }
      if (value.portions.isNotEmpty && !options.supported) {
        throw const ApiException(501);
      }
      if (options.supported) {
        final allowed = switch (value.food!) {
          Food.breastMilk => [
            FeedingMethod.left,
            FeedingMethod.right,
            FeedingMethod.both,
          ],
          Food.solidFood => [FeedingMethod.parentFed, FeedingMethod.selfFed],
          _ => [FeedingMethod.bottle],
        };
        if (!allowed.contains(value.method)) throw const ApiException(422);
        if (value.food == Food.solidFood) values['amount'] = '';
        values['food_entries'] = jsonEncode(
          value.food == Food.solidFood
              ? value.portions.map((p) => p.toJson()).toList()
              : [],
        );
      }
      if (values.containsKey('amount_unit')) {
        values['amount_unit'] = value.amountUnit ?? options.defaultUnit;
        if ([
          FeedingMethod.left,
          FeedingMethod.right,
          FeedingMethod.both,
        ].contains(value.method)) {
          values['amount'] = '';
          values['amount_unit'] = '';
        }
      }
    }
    if (kind == CareKind.diaper) {
      if (values.containsKey('tags')) {
        values['tags'] = value.tags;
      } else if (value.tags.isNotEmpty) {
        throw const ApiException(501);
      }
      if (values.containsKey('rash_severity')) {
        values['rash_severity'] = value.rashSeverity;
      } else if (value.rashSeverity.isNotEmpty) {
        throw const ApiException(501);
      }
      if (values.containsKey('rash_cream')) {
        values['rash_cream'] = value.rashCream;
      } else if (value.rashCream) {
        throw const ApiException(501);
      }
      values.addAll({
        'wet': value.wet,
        'solid': value.solid,
        'color': value.color,
      });
    }
    await api.saveOperation(
      'workspace/resources/$resource/',
      value.operationKey,
      form: {
        'values': jsonEncode(values),
        if (timer != null) 'timer_id': '${timer.id}',
      },
    );
    await reminders.recordCare(
      childId,
      resource,
      DateTime.parse(values[timed || quickFood ? 'end' : 'time'] as String),
      serverNow: serverNow,
    );
    if (quickFood) {
      clearFoodDraft();
    } else {
      clearDraft(kind);
      _active.remove(kind);
    }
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
        dose.resolved ||
        _skips.containsKey(dose.id)) {
      throw const ApiException(409);
    }
    if (actualTime != null && actualTime.isAfter(serverNow)) {
      throw const FormatException('Future time');
    }
    final payload = _confirmations.putIfAbsent(
      dose.id,
      () => {
        if (!dose.unscheduled)
          'scheduled_at': dose.scheduledAt.toUtc().toIso8601String(),
        'expected_signature': dose.signature,
        'request_key': _uuid(),
        'time_mode': actualTime == null && api.offline == null
            ? 'now'
            : 'explicit',
        'taken_at': (actualTime ?? (api.offline != null ? serverNow : null))
            ?.toUtc()
            .toIso8601String(),
        if (!dose.unscheduled) 'confirm_early': allowEarly,
      },
    );
    // Persist before sending so a retry after process death replays exactly
    // the same request, including the original time mode and UUID.
    await persistDrafts();
    Map<String, dynamic> result;
    try {
      result = await api.saveOperation(
        'treatments/${dose.treatmentId}/${dose.unscheduled ? 'record' : 'confirm'}/',
        payload['request_key'] as String,
        json: payload,
      );
    } on ApiException catch (error) {
      if (!error.uncertain) {
        _confirmations.remove(dose.id);
        await persistDrafts();
      }
      rethrow;
    }
    dose.pending = result['_pending'] == true;
    if (!dose.pending) {
      dose.takenAt = DateTime.parse(result['taken_at'] as String).toLocal();
    }
    _confirmations.remove(dose.id);
    await persistDrafts();
    await reminders.removeDose(dose.id);
    try {
      await _load();
    } on ApiException {
      /* keep confirmed result */
    }
  });
  @override
  Future<void> skipDose(ScheduledDose dose) => _operation(() async {
    if (dose.childId != childId ||
        dose.treatmentId == null ||
        !dose.canSkip ||
        dose.resolved ||
        _confirmations.containsKey(dose.id)) {
      throw const ApiException(409);
    }
    final payload = _skips.putIfAbsent(
      dose.id,
      () => {
        'scheduled_at': dose.scheduledAt.toUtc().toIso8601String(),
        'expected_signature': dose.signature,
        'request_key': _uuid(),
      },
    );
    await persistDrafts();
    Map<String, dynamic> result;
    try {
      result = await api.saveOperation(
        'treatments/${dose.treatmentId}/skip/',
        payload['request_key'] as String,
        json: payload,
      );
    } on ApiException catch (error) {
      if (!error.uncertain) {
        _skips.remove(dose.id);
        await persistDrafts();
      }
      rethrow;
    }
    dose.pending = result['_pending'] == true;
    if (!dose.pending) {
      dose.skippedAt = DateTime.parse(
        result['recorded_at'] as String,
      ).toLocal();
    }
    _skips.remove(dose.id);
    await reminders.removeDose(dose.id);
    await persistDrafts();
    try {
      await _load();
    } on ApiException {
      // Keep the acknowledged outcome even if the following refresh fails.
    }
  });
}
