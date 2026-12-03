import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/health/health_kind.dart';
import 'package:babybuddy_mobile/features/health/health_store.dart';
import 'support/bath_fakes.dart';
import 'support/health_fakes.dart';

class EditApi extends HealthFakeApi {
  String note = 'Original', child = '7', tags = 'one, two';
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path == 'workspace/resources/weight/42/' && form == null) {
      return {
        'id': 42,
        'can_change': healthAdd,
        'fields': [
          field('child', 'child-choice', value: child),
          field('weight', 'number', value: '7.2'),
          field('unit', 'hidden', value: 'kg'),
          field('date', 'date', value: '2026-12-02'),
          field('notes', 'textarea', value: note),
          field('tags', 'tags', value: tags),
        ],
      };
    }
    return super.request(path, json: json, form: form);
  }
}

void main() {
  late EditApi api;
  late HealthRecordStore edit;
  setUp(() {
    api = EditApi();
    edit = HealthRecordStore(
      api,
      '7',
      HealthKind.weight,
      recordId: 42,
      storage: BathMemoryStorage(),
    );
  });
  tearDown(() {
    edit.dispose();
    api.close();
  });
  test(
    'preserves tags updated by another caregiver and the recorded unit',
    () async {
      await edit.initialize();
      expect(edit.value('weight'), '7.2');
      edit.update('weight', '7,4');
      api.tags = 'another';
      api.note = 'Later note';
      expect(await edit.save(), true);
      expect(api.healthWrites.single, containsPair('tags', 'another'));
      expect(api.healthWrites.single, containsPair('notes', 'Later note'));
      expect(api.healthWrites.single, containsPair('unit', 'kg'));
      expect(api.healthWrites.single, containsPair('weight', '7.4'));
    },
  );
  test(
    'explicit tag edits are persisted and conflicting tags are rejected',
    () async {
      await edit.initialize();
      edit.update('tags', '"Em casa", Rotina');
      expect(await edit.save(), true);
      expect(api.healthWrites.single['tags'], '"Em casa", Rotina');
    },
  );
  test('conflicting tag edit is rejected', () async {
    await edit.initialize();
    edit.update('tags', 'mine');
    api.tags = 'updated elsewhere';
    expect(await edit.save(), false);
    expect((edit.error as ApiException).status, 409);
    expect(api.healthWrites, isEmpty);
  });
  test('conflicting field can be reloaded without a write', () async {
    await edit.initialize();
    edit.update('notes', 'Mine');
    api.note = 'Changed';
    expect(await edit.save(), false);
    expect((edit.error as ApiException).status, 409);
    expect(api.healthWrites, isEmpty);
    await edit.discardEdit();
    expect(edit.value('notes'), 'Changed');
  });
  test(
    'another child or a revoked edit permission prevents the write',
    () async {
      api.child = '8';
      await edit.initialize();
      expect(edit.ready, false);
      api.child = '7';
      await edit.initialize();
      edit.update('notes', 'Mine');
      api.healthAdd = false;
      expect(await edit.save(), false);
      expect(api.healthWrites, isEmpty);
    },
  );
}
