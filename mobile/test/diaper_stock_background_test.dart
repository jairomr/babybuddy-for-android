import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/reminders/diaper_stock_background.dart';
import 'package:babybuddy_mobile/features/session/session_storage.dart';

class StockStorage extends SessionStorage {
  Map<String, dynamic>? value = {'address': 'http://localhost', 'cookies': []};
  @override
  Future<Map<String, dynamic>?> read(String key) async => value;
}

class BackgroundApi extends BabyBuddyApi {
  BackgroundApi(super.address);
  bool valid = true, closed = false;
  int status = 200;
  @override
  Future<bool> session() async {
    username = 'tester';
    return valid;
  }

  @override
  void close() {
    closed = true;
    super.close();
  }

  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (status != 200) throw ApiException(status);
    return {
      'alerts': [
        {
          'key': 'diaper:7:1',
          'child_id': 7,
          'title': 'Stock',
          'body': 'Low',
          'status': 'low',
        },
      ],
    };
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('org.babybuddy.preview/diaper-stock-sync');
  test(
    'background uses secure session and reports success, expiry and transient errors',
    () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return call.method == 'language' ? 'pt-BR' : null;
          });
      final storage = StockStorage();
      late BackgroundApi api;
      Future<void> run({bool valid = true, int status = 200}) async {
        await runDiaperStockSync(
          storage: storage,
          createApi: (address) => api = BackgroundApi(address)
            ..valid = valid
            ..status = status,
        );
      }

      await run();
      expect(calls.last.method, 'done');
      expect(api.language, 'pt-BR');
      expect(api.closed, isTrue);
      expect((calls.last.arguments as Map)['items'], hasLength(1));
      await run(valid: false);
      expect(calls.last.method, 'expired');
      await run(status: 500);
      expect(calls.last.method, 'failed');
      await run(status: 401);
      expect(calls.last.method, 'expired');
      storage.value = null;
      await run();
      expect(calls.last.method, 'expired');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    },
  );
}
