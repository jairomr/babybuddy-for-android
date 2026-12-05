import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import '../../core/network/babybuddy_api.dart';
import '../../core/network/care_events.dart';
import '../session/session_storage.dart';
import 'widget_action.dart';

/// Read-only background reconciliation. Credentials never cross the native bridge.
Future<void> runWidgetSync() async {
  WidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('org.babybuddy.preview/widget-sync');
  BabyBuddyApi? api;
  CareEventWatcher? watcher;
  try {
    final saved = await const SessionStorage().read('session');
    if (saved == null) throw const CareSessionExpired();
    final client = BabyBuddyApi(saved['address'] as String)
      ..importSession(saved);
    api = client;
    if (!await client.session()) throw const CareSessionExpired();
    await client.enableOffline();
    await client.offline?.synchronize(probe: true);
    Future<void> refresh() async {
      final config = await channel.invokeMapMethod<String, dynamic>('targets');
      if (config == null) throw const CareSessionExpired();
      client.language = config['language'] as String? ?? 'en';
      for (final raw in config['targets'] as List) {
        final target = Map<String, dynamic>.from(raw as Map);
        try {
          final result = await WidgetAction(
            client,
          ).execute({...target, 'operation': 'refresh', 'action': 'feeding'});
          final applied = await channel.invokeMethod<bool>('records', {
            ...target,
            'generation': config['generation'],
            'result': result,
          });
          if (applied != true) throw StateError('Newer widget action');
        } on ApiException catch (error) {
          if ([401, 403].contains(error.status)) {
            throw const CareSessionExpired();
          }
          rethrow;
        }
      }
    }

    channel.setMethodCallHandler((call) async {
      if (call.method == 'stop') {
        watcher?.stop();
        client.close();
      }
    });
    final mode = await channel.invokeMethod<String>('mode');
    if (mode == 'once' || !client.supportsCareEvents) {
      await refresh();
      await channel.invokeMethod<void>('done');
      client.close();
      return;
    }
    watcher = CareEventWatcher(
      connect: client.careEvents,
      refresh: refresh,
      onExpired: () {
        client.close();
        channel.invokeMethod<void>('expired');
      },
    );
    watcher.start();
  } catch (error) {
    watcher?.stop();
    api?.close();
    await channel.invokeMethod<void>(
      error is CareSessionExpired ? 'expired' : 'done',
    );
  }
}
