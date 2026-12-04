import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/reminders/diaper_stock_alerts.dart';

class StockApi extends BabyBuddyApi {
  StockApi() : super('http://localhost');
  int status = 200;
  List<Map<String, dynamic>> rows = [];
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    expect(path, 'diaper-inventory/alerts/');
    if (status != 200) throw ApiException(status);
    return {'alerts': rows};
  }
}

void main() {
  test(
    'server episodes remain stable across recalculation and map to native alarms',
    () async {
      final api = StockApi();
      api.rows = [
        {
          'key': 'diaper:7:3',
          'child_id': 7,
          'title': 'Diaper inventory',
          'body': 'Three days',
          'status': 'low',
        },
      ];
      final rows = await readDiaperAlerts(api);
      final now = DateTime.utc(2026, 12, 4);
      final first = diaperReminderPlan(
        rows,
        scope: 'server|user',
        deviceNow: now,
      ).single;
      final later = diaperReminderPlan(
        rows,
        scope: 'server|user',
        deviceNow: now.add(const Duration(hours: 1)),
      ).single;
      expect(first['key'], later['key']);
      expect(first['kind'], 'diaper_stock');
      expect(first['body'], 'Three days');
      expect(
        first['at'],
        now.add(const Duration(seconds: 2)).millisecondsSinceEpoch,
      );
      api.rows = [];
      expect(await readDiaperAlerts(api), isEmpty);
    },
  );
  test(
    'old servers and forbidden data are omitted; other failures propagate',
    () async {
      final api = StockApi();
      for (final status in [403, 404]) {
        api.status = status;
        expect(await readDiaperAlerts(api), isEmpty);
      }
      for (final status in [401, 500]) {
        api.status = status;
        await expectLater(readDiaperAlerts(api), throwsA(isA<ApiException>()));
      }
      expect(
        diaperReminderPlan([], scope: 's', deviceNow: DateTime.now()),
        isEmpty,
      );
    },
  );
}
