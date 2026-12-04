import '../../core/network/babybuddy_api.dart';

/// The server owns forecasting, the current size and the latched alert episode.
Future<List<Map<String, dynamic>>> readDiaperAlerts(BabyBuddyApi api) async {
  try {
    final result = await api.request('diaper-inventory/alerts/');
    return (result['alerts'] as List? ?? [])
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList();
  } on ApiException catch (error) {
    if ([403, 404].contains(error.status)) return [];
    rethrow;
  }
}

List<Map<String, dynamic>> diaperReminderPlan(
  List<Map<String, dynamic>> rows, {
  required String scope,
  required DateTime deviceNow,
}) => rows
    .map(
      (row) => <String, dynamic>{
        'key': '$scope|${row['key']}',
        'kind': 'diaper_stock',
        'title': row['title'],
        'body': row['body'],
        'at': deviceNow.add(const Duration(seconds: 2)).millisecondsSinceEpoch,
        'expires': deviceNow
            .add(const Duration(days: 1))
            .millisecondsSinceEpoch,
      },
    )
    .toList();
