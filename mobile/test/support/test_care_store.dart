import 'dart:async';
import 'package:babybuddy_mobile/features/care/care_store.dart';

class TestCareStore extends CareStore {
  TestCareStore({super.clock, bool seedDoses = true}) {
    childId = 'bia';
    if (!seedDoses) return;
    final now = clock();
    for (final child in children.keys) {
      for (var day = 0; day < 3; day++) {
        for (final hour in [8, 18]) {
          doses.add(
            ScheduledDose(
              id: '$child-$day-$hour',
              childId: child,
              title: 'Medicação de teste',
              detail: '1 mL',
              scheduledAt: DateTime(now.year, now.month, now.day + day, hour),
            ),
          );
        }
      }
    }
  }
  static const children = {'bia': 'Bia', 'leo': 'Léo'};
  @override
  Map<String, String> get childNames => children;
  final List<CareEntry> _entries = [];
  final Map<String, DateTime> _timers = {};
  String _key(CareKind kind) => '$childId-${kind.name}';
  @override
  List<CareEntry> get entries =>
      _entries.where((e) => e.childId == childId).toList()
        ..sort((a, b) => b.time.compareTo(a.time));
  @override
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

  @override
  FutureOr<void> selectChild(String id) {
    if (!children.containsKey(id)) throw ArgumentError.value(id);
    childId = id;
    notifyListeners();
  }

  @override
  DateTime? startedAt(CareKind kind) => _timers[_key(kind)];
  @override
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

  @override
  FutureOr<void> save(CareKind kind) => _save(kind);
  @override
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
            !CareStore.methodsFor(value.food!).contains(value.method))) {
      throw StateError('Choose food and method');
    }
    final amount = [CareKind.feeding, CareKind.pumping].contains(kind)
        ? CareStore.parseAmount(value.amount)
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

  @override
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

  @override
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
}
