import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'feeding_catalog_test.dart' show FeedingApi;
import 'support/bath_fakes.dart';
import 'support/reminder_channel.dart';

void main() {
  mockReminderChannel();
  test(
    'widget stop survives restoration and applies only to the same timer',
    () async {
      final api = FeedingApi();
      addTearDown(api.close);
      final storage = BathMemoryStorage();
      final store = ApiCareStore(api, storage: storage);
      addTearDown(store.dispose);
      await store.initialize();
      final start = store.startedAt(CareKind.feeding)!;
      final stop = start;
      store.draft(CareKind.feeding)
        ..food = Food.breastMilk
        ..method = FeedingMethod.left
        ..stoppedAt = stop
        ..stoppedTimerStart = start;
      await store.persistDrafts();
      final restored = ApiCareStore(api, storage: storage);
      addTearDown(restored.dispose);
      await restored.initialize();
      expect(restored.draft(CareKind.feeding).stoppedAt, stop);
      await restored.save(CareKind.feeding);
      expect(DateTime.parse(api.writes.last['end'] as String), stop.toUtc());
      restored.draft(CareKind.feeding)
        ..food = Food.breastMilk
        ..method = FeedingMethod.left
        ..stoppedAt = stop
        ..stoppedTimerStart = start.subtract(const Duration(days: 1));
      await restored.save(CareKind.feeding);
      expect(
        DateTime.parse(api.writes.last['end'] as String),
        isNot(stop.toUtc()),
      );
    },
  );
}
