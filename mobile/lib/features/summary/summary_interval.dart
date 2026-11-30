/// Visual progress against a caregiver-configured interval, not a clinical rating.
enum SummaryIntervalState { normal, warning, overdue }

SummaryIntervalState summaryIntervalState(Duration? elapsed, int? minutes) {
  if (elapsed == null || minutes == null || minutes <= 0) {
    return SummaryIntervalState.normal;
  }
  final limit = Duration(minutes: minutes).inMicroseconds;
  if (elapsed.inMicroseconds > limit) {
    return SummaryIntervalState.overdue;
  }
  if (elapsed.inMicroseconds * 100 >= limit * 80) {
    return SummaryIntervalState.warning;
  }
  return SummaryIntervalState.normal;
}
