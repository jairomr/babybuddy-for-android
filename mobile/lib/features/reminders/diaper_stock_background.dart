import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import '../../core/network/babybuddy_api.dart';
import '../session/session_storage.dart';
import 'diaper_stock_alerts.dart';

Future<void> runDiaperStockSync({
  SessionStorage storage = const SessionStorage(),
  BabyBuddyApi Function(String)? createApi,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('org.babybuddy.preview/diaper-stock-sync');
  BabyBuddyApi? api;
  try {
    final saved = await storage.read('session');
    if (saved == null) throw const ApiException(401);
    final client = (createApi ?? BabyBuddyApi.new)(saved['address'] as String)
      ..importSession(saved);
    api = client;
    client.language = await channel.invokeMethod<String>('language') ?? 'en';
    if (!await client.session()) throw const ApiException(401);
    final rows = await readDiaperAlerts(client);
    await channel.invokeMethod<void>('done', {
      'items': diaperReminderPlan(
        rows,
        scope: '${client.base}|${client.username}',
        deviceNow: DateTime.now(),
      ),
    });
  } catch (error) {
    await channel.invokeMethod<void>(
      error is ApiException && error.status == 401 ? 'expired' : 'failed',
    );
  } finally {
    api?.close();
  }
}
