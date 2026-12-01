import '../../l10n/app_localizations.dart';

({int years, int months, int days})? childAge(DateTime? birth, DateTime now) {
  if (birth == null) return null;
  final start = DateTime.utc(birth.year, birth.month, birth.day);
  final end = DateTime.utc(now.year, now.month, now.day);
  if (start.isAfter(end)) return null;
  DateTime anniversary(int months) {
    final month = DateTime.utc(start.year, start.month + months);
    final last = DateTime.utc(month.year, month.month + 1, 0).day;
    return DateTime.utc(month.year, month.month, start.day.clamp(1, last));
  }

  var months = (end.year - start.year) * 12 + end.month - start.month;
  if (anniversary(months).isAfter(end)) months--;
  return (
    years: months ~/ 12,
    months: months % 12,
    days: end.difference(anniversary(months)).inDays,
  );
}

String? childAgeLabel(DateTime? birth, DateTime now, AppLocalizations l) {
  final age = childAge(birth, now);
  if (age == null) return null;
  return [
    if (age.years > 0) l.childAgeYears(age.years),
    if (age.months > 0) l.childAgeMonths(age.months),
    if (age.days > 0 || (age.years == 0 && age.months == 0))
      l.childAgeDays(age.days),
  ].join(' · ');
}
