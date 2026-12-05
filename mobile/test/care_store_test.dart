import 'support/test_care_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/care/amount_scale.dart';

void main() {
  late DateTime now;
  late CareStore store;
  setUp(() {
    now = DateTime(2026, 11, 29, 12);
    store = TestCareStore(clock: () => now);
  });
  tearDown(() => store.dispose());
  test(
    'forecast crosses midnight and includes 30 hours ahead, scoped to child',
    () {
      now = DateTime.utc(2026, 12, 5, 23, 30);
      store.doses.clear();
      for (final hours in [0, 24, 29, 30, 31]) {
        store.doses.add(
          ScheduledDose(
            id: '$hours',
            childId: store.childId,
            scheduledAt: now.add(Duration(hours: hours)),
          ),
        );
      }
      store.doses.add(
        ScheduledDose(id: 'other', childId: 'other', scheduledAt: now),
      );
      expect(store.medicationForecast().map((dose) => dose.id), [
        '0',
        '24',
        '29',
      ]);
      now = now.add(const Duration(hours: 1));
      expect(store.medicationForecast().map((dose) => dose.id), contains('30'));
    },
  );
  test('repeated starts preserve the original timer', () {
    store.start(CareKind.feeding);
    final start = store.startedAt(CareKind.feeding);
    now = now.add(const Duration(minutes: 5));
    store.start(CareKind.feeding);
    expect(store.startedAt(CareKind.feeding), start);
  });
  test(
    'saving feeding captures choices and optional amount then clears draft',
    () {
      store.start(CareKind.feeding);
      final draft = store.draft(CareKind.feeding)
        ..food = Food.breastMilk
        ..method = FeedingMethod.right
        ..notes = 'Sample note'
        ..amount = '12,5';
      now = now.add(const Duration(minutes: 10));
      store.save(CareKind.feeding);
      final entry = store.entries.single;
      expect(entry.amount, 12.5);
      expect(entry.method, FeedingMethod.right);
      expect(entry.notes, draft.notes);
      expect(
        entry.time.difference(entry.startedAt!),
        const Duration(minutes: 10),
      );
      expect(store.startedAt(CareKind.feeding), isNull);
      expect(store.draft(CareKind.feeding).notes, isEmpty);
    },
  );
  test('draft survives reopening and child switching without leaking', () {
    store.start(CareKind.feeding);
    store.draft(CareKind.feeding).notes = 'Bia draft';
    store.selectChild('leo');
    expect(store.startedAt(CareKind.feeding), isNull);
    expect(store.draft(CareKind.feeding).notes, isEmpty);
    store.selectChild('bia');
    expect(store.draft(CareKind.feeding).notes, 'Bia draft');
    expect(store.startedAt(CareKind.feeding), isNotNull);
  });
  test('invalid amount cannot stop timer or erase draft', () {
    store.start(CareKind.pumping);
    store.draft(CareKind.pumping).amount = '-1';
    expect(() => store.save(CareKind.pumping), throwsFormatException);
    expect(store.startedAt(CareKind.pumping), isNotNull);
    expect(store.entries, isEmpty);
  });
  test(
    'blank amount remains absent; invalid and nonfinite values rejected',
    () {
      expect(CareStore.parseAmount(' '), isNull);
      expect(CareStore.parseAmount('0'), 0);
      for (final value in ['NaN', 'Infinity', '-2', 'abc', '1,2,3']) {
        expect(() => CareStore.parseAmount(value), throwsFormatException);
      }
    },
  );
  test(
    'diaper records both choices and notes and resets only after saving',
    () {
      expect(() => store.save(CareKind.diaper), throwsFormatException);
      store.setDiaper(wet: true, solid: true);
      store.draft(CareKind.diaper).notes = 'Sample';
      store.save(CareKind.diaper);
      expect(store.entries.single.wet, isTrue);
      expect(store.entries.single.solid, isTrue);
      expect(store.entries.single.notes, 'Sample');
      expect(store.draft(CareKind.diaper).wet, isFalse);
    },
  );
  test('empty notes and unstarted timers do not create records', () {
    expect(() => store.save(CareKind.note), throwsFormatException);
    expect(() => store.save(CareKind.sleep), throwsStateError);
    expect(store.entries, isEmpty);
  });
  test('amount scale preserves legacy decimal orders and null', () {
    expect(AmountScale.value(-1), isNull);
    expect(AmountScale.position(double.nan), -1);
    expect(AmountScale.position(double.infinity), -1);
    for (final value in [
      0.0,
      0.5,
      1.0,
      9.0,
      10.0,
      12.5,
      100.0,
      250.0,
      1000.0,
    ]) {
      expect(AmountScale.value(AmountScale.position(value)), value);
    }
  });
  test('food options match the legacy method choices', () {
    expect(CareStore.methodsFor(Food.breastMilk), FeedingMethod.values);
    for (final food in [Food.formula, Food.fortifiedMilk, Food.solidFood]) {
      expect(CareStore.methodsFor(food), [
        FeedingMethod.bottle,
        FeedingMethod.parentFed,
        FeedingMethod.selfFed,
      ]);
    }
    store.start(CareKind.feeding);
    expect(() => store.save(CareKind.feeding), throwsStateError);
  });
  test('dose uses injected clock and refuses a second administration', () {
    final dose = store.dosesForDays(1).first;
    store.confirmDose(dose);
    expect(dose.takenAt, now);
    expect(() => store.confirmDose(dose), throwsStateError);
    expect(store.entries, hasLength(1));
  });
  test('early administration requires explicit intent', () {
    final dose = store.dosesForDays(1).last;
    expect(() => store.confirmDose(dose), throwsStateError);
    store.confirmDose(dose, allowEarly: true);
    expect(dose.takenAt, now);
  });
  test('previous time is preserved without rescheduling doses', () {
    final dose = store.dosesForDays(1).first;
    final next = store.dosesForDays(1).last.scheduledAt;
    final actual = now.subtract(const Duration(minutes: 15));
    store.confirmDose(dose, actualTime: actual);
    expect(dose.takenAt, actual);
    expect(store.dosesForDays(1).last.scheduledAt, next);
  });
  test('future actual time and wrong-child dose cannot be saved', () {
    final dose = store.dosesForDays(1).first;
    expect(
      () => store.confirmDose(
        dose,
        actualTime: now.add(const Duration(minutes: 1)),
      ),
      throwsFormatException,
    );
    store.selectChild('leo');
    expect(() => store.confirmDose(dose), throwsStateError);
    expect(dose.takenAt, isNull);
  });
  test('agenda uses local-day boundaries and filters children', () {
    expect(store.dosesForDays(1), hasLength(2));
    expect(store.dosesForDays(3), hasLength(6));
    now = now.add(const Duration(days: 1));
    expect(store.dosesForDays(1), hasLength(2));
    expect(
      store
          .dosesForDays(1)
          .every((d) => d.scheduledAt.day == 30 && d.childId == 'bia'),
      isTrue,
    );
  });
}
