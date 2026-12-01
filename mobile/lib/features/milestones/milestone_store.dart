import 'package:flutter/foundation.dart';
import '../../core/network/babybuddy_api.dart';

DateTime calendarDay(DateTime value) =>
    DateTime(value.year, value.month, value.day);
String milestoneDate(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

class Milestone {
  Milestone(Map<String, dynamic> data)
    : code = data['code'] as String,
      text = data['text'] as String,
      source = data['source'] as String,
      description = data['description'] as String? ?? '',
      achievedOn = data['achieved_on'] == null
          ? null
          : DateTime.parse(data['achieved_on'] as String),
      start = data['starts_on'] == null
          ? null
          : DateTime.parse(data['starts_on'] as String),
      end = DateTime.parse(data['expected_on'] as String),
      achieved = data['achieved_on'] != null,
      expected = data['status'] == 'expected';
  final String code, text, source, description;
  final DateTime? achievedOn;
  final DateTime? start;
  final DateTime end;
  final bool achieved, expected;
  Milestone recorded(DateTime day) => Milestone({
    'code': code,
    'text': text,
    'source': source,
    'description': description,
    'starts_on': start?.toIso8601String(),
    'expected_on': end.toIso8601String(),
    'achieved_on': milestoneDate(day),
    'status': 'achieved',
  });
  bool pendingAt(DateTime day) =>
      (achievedOn == null || achievedOn!.isAfter(day)) &&
      !(start ?? end).isAfter(day);
  bool visibleOn(DateTime day) =>
      !achieved &&
      expected &&
      (start == null || !calendarDay(day).isBefore(start!)) &&
      !calendarDay(day).isAfter(end);
}

class MilestoneStore extends ChangeNotifier {
  MilestoneStore(this.api, this.childId, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now;
  final BabyBuddyApi api;
  final String childId;
  final DateTime Function() clock;
  List<Milestone> _items = [];
  List<Milestone> get items =>
      _items.where((item) => item.visibleOn(clock())).toList();
  bool periodView = false;
  DateTime? _month;
  DateTime get month => _month ?? DateTime(clock().year, clock().month);
  DateTime cutoffFor(DateTime month) {
    final end = DateTime(month.year, month.month + 1, 0);
    final today = calendarDay(clock());
    return end.isAfter(today) ? today : end;
  }

  DateTime get cutoff => cutoffFor(month);
  List<Milestone> _achievements = [];
  List<Milestone> get pendingItems =>
      _items.where((item) => item.pendingAt(cutoff)).toList()
        ..sort((a, b) => a.end.compareTo(b.end));
  List<Milestone> get achievedItems =>
      _achievements
          .where(
            (item) =>
                item.achievedOn != null &&
                !item.achievedOn!.isBefore(month) &&
                !item.achievedOn!.isAfter(cutoff),
          )
          .toList()
        ..sort((a, b) => b.achievedOn!.compareTo(a.achievedOn!));
  Future<void> changeMonth(int offset) async {
    if (loading || saving) return;
    final target = DateTime(month.year, month.month + offset);
    if (target.isAfter(DateTime(clock().year, clock().month)) ||
        target.year < 1901) {
      return;
    }
    loading = true;
    error = null;
    changed();
    try {
      await _read(month: target);
    } catch (failure) {
      error = failure;
    } finally {
      loading = false;
      changed();
    }
  }

  DateTime? birthDate;
  bool loading = false, saving = false, canMark = false;
  Object? error;
  String? uncertainCode;
  bool _alive = true;
  void changed() {
    if (_alive) notifyListeners();
  }

  Future<void> _read({DateTime? month}) async {
    final target = month ?? this.month;
    final day = periodView ? cutoffFor(target) : clock();
    final data = await api.request(
      'milestones/?child_id=${Uri.encodeQueryComponent(childId)}&day=${milestoneDate(day)}',
    );
    List<Milestone>? history;
    if (periodView) {
      final report = await api.request(
        'reports/milestones-achieved/?child_id=${Uri.encodeQueryComponent(childId)}',
      );
      if (report['milestones'] is! List) throw const ApiException(501);
      history = (report['milestones'] as List)
          .map(
            (row) => Milestone({
              ...Map<String, dynamic>.from(row as Map),
              'starts_on': null,
              'achieved_on': row['day'],
              'status': 'achieved',
            }),
          )
          .toList();
    }
    _items = (data['items'] as List)
        .map((item) => Milestone(Map<String, dynamic>.from(item as Map)))
        .toList();
    if (periodView) {
      _month = target;
      _achievements = history!;
    }
    birthDate = DateTime.parse(data['birth_date'] as String);
    canMark = data['can_mark'] == true;
    uncertainCode = null;
  }

  Future<void> refresh() async {
    if (loading || saving) return;
    loading = true;
    error = null;
    changed();
    try {
      await _read();
    } catch (failure) {
      error = failure;
    } finally {
      loading = false;
      changed();
    }
  }

  Future<void> mark(Milestone item, DateTime day) async {
    if (saving || loading || !canMark || uncertainCode != null) return;
    final date = calendarDay(day);
    if (birthDate == null ||
        date.isBefore(birthDate!) ||
        date.isAfter(calendarDay(clock()))) {
      error = const ApiException(422);
      changed();
      return;
    }
    saving = true;
    error = null;
    changed();
    try {
      await api.request(
        'milestones/observation/',
        json: {
          'child_id': int.parse(childId),
          'code': item.code,
          'day': milestoneDate(date),
          'achieved': true,
        },
      );
      if (periodView) {
        final recorded = item.recorded(date);
        _items = [
          for (final row in _items) row.code == item.code ? recorded : row,
        ];
        _achievements.removeWhere((row) => row.code == item.code);
        _achievements.add(recorded);
        try {
          await _read();
        } catch (failure) {
          error = failure;
        }
      } else {
        _items.removeWhere((entry) => entry.code == item.code);
      }
    } catch (failure) {
      error = failure;
      if (failure is ApiException && failure.uncertain) {
        uncertainCode = item.code;
        try {
          await _read();
        } catch (_) {
          /* Keep writes blocked until refreshed. */
        }
      }
    } finally {
      saving = false;
      changed();
    }
  }

  @override
  void dispose() {
    _alive = false;
    super.dispose();
  }
}
