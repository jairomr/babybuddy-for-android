import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/more/more_store.dart';

class MoreApi extends BabyBuddyApi {
  MoreApi() : super('https://example.test');
  Object? failure;
  bool canChange = true;
  String first = 'Original', last = 'Last';
  final writes = <Map<String, dynamic>>[];
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (json != null || form != null) {
      writes.add(json ?? jsonDecode(form!['values']!) as Map<String, dynamic>);
      if (failure != null) throw failure!;
      return {'ok': true};
    }
    return {
      'id': 7,
      'kind': 'children',
      'can_change': canChange,
      'fields': [
        {'name': 'first_name', 'value': first},
        {'name': 'last_name', 'value': last},
        {'name': 'picture', 'type': 'file', 'value': ''},
      ],
    };
  }
}

void main() {
  test(
    'profile preserves fresh unedited values and detects concurrent edited fields',
    () async {
      final api = MoreApi();
      addTearDown(api.close);
      final store = MoreStore(api, '7', 'workspace/resources/children/7/');
      addTearDown(store.dispose);
      await store.load();
      api.last = 'Updated elsewhere';
      expect(await store.saveProfile({'first_name': 'New'}), isTrue);
      expect(api.writes.single, {
        'first_name': 'New',
        'last_name': 'Updated elsewhere',
      });
      api.first = 'Another caregiver';
      expect(await store.saveProfile({'first_name': 'Conflict'}), isFalse);
      expect(
        store.error,
        isA<ApiException>().having((e) => e.status, 'status', 409),
      );
      expect(api.writes.length, 1);
    },
  );
  test('permission revoked between load and save prevents writes', () async {
    final api = MoreApi();
    addTearDown(api.close);
    final store = MoreStore(api, '7', 'profile');
    addTearDown(store.dispose);
    await store.load();
    api.canChange = false;
    expect(await store.saveProfile({'first_name': 'New'}), isFalse);
    expect(api.writes, isEmpty);
  });
  test(
    'uncertain stock adjustment cannot be sent twice before reconciliation',
    () async {
      final api = MoreApi()..failure = const ApiException(0, uncertain: true);
      addTearDown(api.close);
      final store = MoreStore(api, '7', 'stock');
      addTearDown(store.dispose);
      await store.load();
      final payload = {
        'size': 'M',
        'quantity': 20,
        'operation': 'add',
        'note': 'Test',
      };
      expect(await store.write('stock/', payload), isFalse);
      expect(await store.write('stock/', payload), isFalse);
      expect(api.writes.length, 1);
      api.failure = null;
      await store.load();
      expect(store.uncertain, isFalse);
    },
  );
  test('confirmed stock correction accepts a zero balance', () async {
    final api = MoreApi();
    addTearDown(api.close);
    final store = MoreStore(api, '7', 'stock');
    addTearDown(store.dispose);
    expect(
      await store.write('stock/', {'operation': 'set', 'quantity': 0}),
      isTrue,
    );
    expect(api.writes.single['quantity'], 0);
  });
}
