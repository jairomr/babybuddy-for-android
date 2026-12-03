import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/home_widgets/widget_action.dart';
import 'diaper_cream_test.dart' show DiaperApi;
import 'widget_action_test.dart' show WidgetApi;
import 'support/bath_fakes.dart';
import 'support/reminder_channel.dart';

class DelayedWidgetApi extends WidgetApi {
  DateTime deviceNow = DateTime.utc(2026, 12, 1, 10);
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, String>? form,
    Map<String, dynamic>? json,
  }) async {
    if (form != null) deviceNow = deviceNow.add(const Duration(seconds: 45));
    return super.request(path, form: form, json: json);
  }
}

class DelayedCareApi extends DiaperApi {
  DateTime deviceNow = bathNow.subtract(const Duration(minutes: 2));
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, String>? form,
    Map<String, dynamic>? json,
  }) async {
    if (path.startsWith('workspace/resources/timers/')) {
      deviceNow = deviceNow.add(const Duration(seconds: 45));
    }
    return super.request(path, form: form, json: json);
  }
}

void main() {
  mockReminderChannel();
  test(
    'slow confirmed diaper write does not reset elapsed time to zero',
    () async {
      final api = DelayedWidgetApi();
      addTearDown(api.close);
      final result = await WidgetAction(api, deviceClock: () => api.deviceNow)
          .execute({
            'scope': '${api.base}|parent',
            'child': '1',
            'operation': 'saveDiaper',
            'wet': true,
            'solid': false,
            'color': '',
          });
      final records = result['records'] as Map;
      expect(records['serverOffset'], 0);
      expect(
        api.deviceNow.millisecondsSinceEpoch - (records['diaperLast'] as int),
        45000,
      );
      expect(api.writes, hasLength(1));
    },
  );
  test('later API requests do not make server clock run behind', () async {
    final api = DelayedCareApi();
    addTearDown(api.close);
    final store = ApiCareStore(
      api,
      storage: BathMemoryStorage(),
      deviceClock: () => api.deviceNow,
    );
    addTearDown(store.dispose);
    await store.initialize();
    expect(store.serverNow, bathNow.add(const Duration(seconds: 45)));
    api.deviceNow = api.deviceNow.add(const Duration(minutes: 1));
    expect(store.serverNow, bathNow.add(const Duration(seconds: 105)));
  });
}
