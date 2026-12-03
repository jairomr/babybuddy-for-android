import '../../core/network/babybuddy_api.dart';
import '../../core/network/care_records.dart';

/// Last completed feeding (not timer start), and last change, across all pages.
Future<Map<String, dynamic>> widgetRecords(
  BabyBuddyApi api,
  String child,
  DateTime serverNow,
  Map profile,
) async {
  final offset = serverNow.difference(DateTime.now()).inMilliseconds;
  final feeding = await latestCareRecord(api, child, 'feedings', serverNow);
  final diaper = await latestCareRecord(api, child, 'changes', serverNow);
  return {
    'observedAt': serverNow.millisecondsSinceEpoch,
    'feedingLast': feeding?.millisecondsSinceEpoch,
    'diaperLast': diaper?.millisecondsSinceEpoch,
    'feedingMinutes': profile['feedingMinutes'],
    'diaperMinutes': profile['diaperMinutes'],
    'serverOffset': offset,
  };
}
