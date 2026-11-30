import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';

void mockReminderChannel() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderService.channel, (call) async {
          if (call.method == 'status') {
            return {'enabled': false, 'allowed': false, 'exact': false};
          }
          return null;
        });
  });
}
