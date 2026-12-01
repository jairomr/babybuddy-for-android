import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/summary/summary_interval.dart';

void main() {
  test('daily target colors retain fractional minutes', () {
    expect(
      summaryIntervalState(const Duration(minutes: 205, seconds: 40), 1440 / 7),
      SummaryIntervalState.warning,
    );
    expect(
      summaryIntervalState(const Duration(minutes: 205, seconds: 45), 1440 / 7),
      SummaryIntervalState.overdue,
    );
  });

  test(
    'uses precise 80 and 100 percent boundaries without rounding elapsed minutes',
    () {
      const limit = 100;
      expect(
        summaryIntervalState(const Duration(minutes: 79, seconds: 59), limit),
        SummaryIntervalState.normal,
      );
      expect(
        summaryIntervalState(const Duration(minutes: 80), limit),
        SummaryIntervalState.warning,
      );
      expect(
        summaryIntervalState(const Duration(minutes: 100), limit),
        SummaryIntervalState.warning,
      );
      expect(
        summaryIntervalState(const Duration(minutes: 100, seconds: 1), limit),
        SummaryIntervalState.overdue,
      );
    },
  );
  test('missing or invalid thresholds and records retain current color', () {
    expect(summaryIntervalState(null, 60), SummaryIntervalState.normal);
    expect(
      summaryIntervalState(const Duration(hours: 5), null),
      SummaryIntervalState.normal,
    );
    expect(
      summaryIntervalState(const Duration(hours: 5), 0),
      SummaryIntervalState.normal,
    );
    expect(
      summaryIntervalState(const Duration(seconds: -1), 60),
      SummaryIntervalState.normal,
    );
  });
}
