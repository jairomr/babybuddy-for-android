import '../reminders/reminder_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import '../../core/network/babybuddy_api.dart';
import '../session/session_storage.dart';
import 'widget_action.dart';

Future<void> runWidgetBackground() async {
  WidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('org.babybuddy.preview/widget-work');
  BabyBuddyApi? api;
  var writing = false;
  try {
    final target = await channel.invokeMapMethod<String, dynamic>('work');
    if (target == null) return;
    final saved = await const SessionStorage().read('session');
    if (saved == null) throw const ApiException(401);
    api = BabyBuddyApi(saved['address'] as String)..importSession(saved);
    api.language = target['language'] as String? ?? 'en';
    writing = target['operation'] != 'refresh';
    final action = WidgetAction(api);
    final result = await action.execute(target);
    if (action.savedAt != null) {
      await ReminderService(api).recordCare(
        target['child'] as String,
        'changes',
        action.savedAt!,
        serverNow: action.savedAt,
      );
    }
    await channel.invokeMethod<void>('done', result);
  } catch (error) {
    await channel.invokeMethod<void>('failed', {
      'uncertain': error is ApiException ? error.uncertain : writing,
      'login': error is ApiException && [401, 403].contains(error.status),
    });
  } finally {
    api?.close();
  }
}
