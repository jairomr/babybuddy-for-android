import 'dart:async';
import '../feeding/feeding_options.dart';
import 'package:flutter/foundation.dart';

enum CareKind { feeding, sleep, tummyTime, pumping, diaper, note, medication }

enum Food { breastMilk, formula, fortifiedMilk, solidFood }

enum FeedingMethod { left, right, both, bottle, parentFed, selfFed }

class CareDraft {
  String notes = '';
  String amount = '';
  String? amountUnit;
  final List<FoodPortion> portions = [];
  Food? food;
  FeedingMethod? method;
  String? lastBreast;
  String color = '';
  bool wet = false;
  bool solid = false;
  bool rashCream = false;
}

class CareEntry {
  const CareEntry({
    required this.childId,
    required this.kind,
    required this.time,
    this.startedAt,
    this.notes = '',
    this.amount,
    this.food,
    this.method,
    this.lastBreast,
    this.color = '',
    this.details = const [],
    this.tags = const [],
    this.noteId,
    this.serverLabel,
    this.webRecordId,
    this.wet = false,
    this.solid = false,
    this.rashCream,
    this.resource,
  });
  final String childId;
  final CareKind kind;
  final DateTime time;
  final DateTime? startedAt;
  final String notes;
  final double? amount;
  final Food? food;
  final FeedingMethod? method;
  final String? lastBreast;
  final String color;
  final List<String> details;
  final List<String> tags;
  final String? noteId;
  final String? serverLabel;
  final String? webRecordId;
  final bool wet;
  final bool solid;
  final bool? rashCream;
  final String? resource;
}

class ScheduledDose {
  ScheduledDose({
    required this.id,
    required this.childId,
    required this.scheduledAt,
    this.title,
    this.detail,
    this.treatmentId,
    this.signature = '',
    this.canConfirm = true,
    this.takenAt,
    this.skippedAt,
    this.canSkip = false,
  });
  final String id;
  final String childId;
  final DateTime scheduledAt;
  DateTime? takenAt;
  DateTime? skippedAt;
  final bool canSkip;
  bool get resolved => takenAt != null || skippedAt != null;
  final String? title;
  final String? detail;
  final int? treatmentId;
  final String signature;
  final bool canConfirm;
}

/// Session-only preview state. Never sends or persists real care records.
class CareStore extends ChangeNotifier {
  CareStore({DateTime Function()? clock, bool demo = true})
    : clock = clock ?? DateTime.now {
    if (!demo) return;
    final now = this.clock();
    for (final child in children.keys) {
      for (var day = 0; day < 3; day++) {
        for (final hour in [8, 18]) {
          doses.add(
            ScheduledDose(
              id: '$child-$day-$hour',
              childId: child,
              scheduledAt: DateTime(now.year, now.month, now.day + day, hour),
            ),
          );
        }
      }
    }
  }
  final DateTime Function() clock;
  static const children = {'bia': 'Bia', 'leo': 'Léo'};
  Map<String, String> get childNames => children;
  Future<Uint8List?>? childPhoto(String id) => null;
  DateTime? childBirthDate(String id) => null;
  bool get isDemo => true;
  bool get busy => false;
  String get serverAddress => '';
  Future<void> reload() async {}
  Future<FeedingOptions> feedingOptions() async => const FeedingOptions(
    supported: true,
    units: {'ml': 'mL', 'l': 'L', 'g': 'g', 'kg': 'kg'},
    defaultUnit: 'ml',
  );
  Future<void> persistDrafts() async {}
  void clearDraft(CareKind kind) => _drafts.remove(_key(kind));
  String childId = 'bia';
  final List<ScheduledDose> doses = [];
  final List<CareEntry> _entries = [];
  final Map<String, DateTime> _timers = {};
  final Map<String, CareDraft> _drafts = {};
  String _key(CareKind kind) => '$childId-${kind.name}';
  List<CareEntry> get entries =>
      _entries.where((e) => e.childId == childId).toList()
        ..sort((a, b) => b.time.compareTo(a.time));
  List<ScheduledDose> dosesForDays(int days) {
    final now = clock();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day + days);
    return doses
        .where(
          (d) =>
              d.childId == childId &&
              !d.scheduledAt.isBefore(start) &&
              d.scheduledAt.isBefore(end),
        )
        .toList();
  }

  FutureOr<void> selectChild(String id) {
    if (!children.containsKey(id)) throw ArgumentError.value(id);
    childId = id;
    notifyListeners();
  }

  CareDraft draft(CareKind kind) =>
      _drafts.putIfAbsent(_key(kind), CareDraft.new);
  CareDraft foodDraft() => _drafts.putIfAbsent(
    '$childId-quick-food',
    () => CareDraft()..food = Food.solidFood,
  );
  void clearFoodDraft() => _drafts.remove('$childId-quick-food');
  DateTime? startedAt(CareKind kind) => _timers[_key(kind)];
  FutureOr<void> start(CareKind kind) {
    if (![
      CareKind.feeding,
      CareKind.sleep,
      CareKind.tummyTime,
      CareKind.pumping,
    ].contains(kind)) {
      throw ArgumentError.value(kind);
    }
    _timers.putIfAbsent(_key(kind), clock);
    notifyListeners();
  }

  void setDiaper({bool? wet, bool? solid, bool? rashCream}) {
    final value = draft(CareKind.diaper);
    if (wet != null) value.wet = wet;
    if (solid != null) value.solid = solid;
    if (rashCream != null) value.rashCream = rashCream;
    notifyListeners();
  }

  static double? parseAmount(String value) {
    if (value.trim().isEmpty) return null;
    final amount = double.tryParse(value.trim().replaceAll(',', '.'));
    if (amount == null || !amount.isFinite || amount < 0) {
      throw const FormatException('Invalid amount');
    }
    return amount;
  }

  FutureOr<void> save(CareKind kind) => _save(kind);
  FutureOr<void> saveFood() => _save(CareKind.feeding, quickFood: true);
  FutureOr<void> _save(CareKind kind, {bool quickFood = false}) {
    final value = quickFood ? foodDraft() : draft(kind);
    if (quickFood &&
        (value.food != Food.solidFood ||
            ![
              FeedingMethod.parentFed,
              FeedingMethod.selfFed,
            ].contains(value.method))) {
      throw StateError('Choose a food feeding method');
    }
    if (kind == CareKind.feeding &&
        (value.food == null ||
            !methodsFor(value.food!).contains(value.method))) {
      throw StateError('Choose food and method');
    }
    final amount = [CareKind.feeding, CareKind.pumping].contains(kind)
        ? parseAmount(value.amount)
        : null;
    if (kind == CareKind.note && value.notes.trim().isEmpty) {
      throw const FormatException('Empty note');
    }
    if (kind == CareKind.diaper && !value.wet && !value.solid) {
      throw const FormatException('Empty diaper');
    }
    if (!quickFood &&
        [
          CareKind.feeding,
          CareKind.sleep,
          CareKind.tummyTime,
          CareKind.pumping,
        ].contains(kind) &&
        startedAt(kind) == null) {
      throw StateError('Timer is not running');
    }
    _entries.add(
      CareEntry(
        childId: childId,
        kind: kind,
        time: clock(),
        startedAt: quickFood ? null : startedAt(kind),
        notes: value.notes.trim(),
        amount: amount,
        food: kind == CareKind.feeding ? value.food : null,
        method: kind == CareKind.feeding ? value.method : null,
        lastBreast:
            kind == CareKind.feeding && value.method == FeedingMethod.both
            ? value.lastBreast
            : null,
        color: value.color,
        wet: value.wet,
        solid: value.solid,
        rashCream: kind == CareKind.diaper ? value.rashCream : null,
      ),
    );
    if (quickFood) {
      clearFoodDraft();
    } else {
      _timers.remove(_key(kind));
      clearDraft(kind);
    }
    notifyListeners();
  }

  FutureOr<void> confirmDose(
    ScheduledDose dose, {
    DateTime? actualTime,
    bool allowEarly = false,
  }) {
    if (!doses.contains(dose) || dose.childId != childId) {
      throw StateError('Wrong dose');
    }
    if (dose.resolved) throw StateError('Already recorded');
    final now = clock();
    final actual = actualTime ?? now;
    if (actual.isAfter(now)) throw const FormatException('Future time');
    if (dose.scheduledAt.isAfter(now) && !allowEarly) {
      throw StateError('Early dose');
    }
    dose.takenAt = actual;
    _entries.add(
      CareEntry(childId: dose.childId, kind: CareKind.medication, time: actual),
    );
    notifyListeners();
  }

  FutureOr<void> skipDose(ScheduledDose dose) {
    if (!doses.contains(dose) ||
        dose.childId != childId ||
        !dose.canSkip ||
        dose.resolved) {
      throw StateError('Dose cannot be skipped');
    }
    dose.skippedAt = clock();
    notifyListeners();
  }

  static List<FeedingMethod> methodsFor(Food food) => food == Food.breastMilk
      ? FeedingMethod.values
      : [FeedingMethod.bottle, FeedingMethod.parentFed, FeedingMethod.selfFed];
}
