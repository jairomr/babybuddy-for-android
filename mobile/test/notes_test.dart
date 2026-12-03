import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/notes/notes_store.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'support/notes_fakes.dart';

void main() {
  test(
    'edited note date survives reopening and is sent with the same record',
    () async {
      final api = NotesFakeApi();
      addTearDown(api.close);
      final storage = NotesMemoryStorage();
      final first = NotesStore(api, '7', id: '3', storage: storage);
      await first.load();
      first.updateTime('2026-11-28T09:28:04');
      await first.persist();
      first.dispose();
      final restored = NotesStore(api, '7', id: '3', storage: storage);
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.values['time'], '2026-11-28T09:28:04');
      expect(await restored.save(), true);
      final fields = api.writes.single['fields'] as Map;
      expect(
        jsonDecode((fields['values'] as List).single)['time'],
        '2026-11-28T09:28:04',
      );
    },
  );
  test(
    'selection enforces the current 10 MB per-file and 90 MB aggregate limits',
    () async {
      final api = NotesFakeApi();
      addTearDown(api.close);
      final files = FakeNoteFiles();
      final store = NotesStore(
        api,
        '7',
        storage: NotesMemoryStorage(),
        files: files,
      );
      addTearDown(store.dispose);
      await store.load();
      await store.pick();
      files.selection = [
        const ApiUpload(path: '/private/large', name: 'large', size: 10000001),
      ];
      await expectLater(store.pick(), throwsA(isA<ApiException>()));
      expect(store.pending, hasLength(1));
      files.selection = List.generate(
        9,
        (i) => ApiUpload(path: '/private/$i', name: '$i', size: 10000000),
      );
      await expectLater(store.pick(), throwsA(isA<ApiException>()));
      expect(store.pending, hasLength(1));
    },
  );
  test('quoted tag names preserve spaces, commas, and unique choices', () {
    final names = ['Pediatra, retorno', 'Sono bom', 'Rotina'];
    expect(noteTagNames(noteTagValue(names)), names);
    expect(noteTagNames('Rotina, Rotina'), ['Rotina']);
  });
  test(
    'draft survives reopen and account/child scopes isolate note and attachments',
    () async {
      final api = NotesFakeApi();
      addTearDown(api.close);
      final storage = NotesMemoryStorage();
      final files = FakeNoteFiles();
      final store = NotesStore(api, '7', storage: storage, files: files);
      await store.load();
      store.updateText('Comprovante');
      store.toggleTag('Exame');
      store.addTag('Exame');
      await store.pick();
      await store.persist();
      store.dispose();
      final restored = NotesStore(api, '7', storage: storage, files: files);
      await restored.load();
      expect(restored.text, 'Comprovante');
      expect(restored.tags, contains('Exame'));
      expect(restored.pending.single.name, 'report.pdf');
      final other = NotesStore(api, '8', storage: storage, files: files);
      await other.load();
      expect(other.pending, isEmpty);
      expect(other.text, 'Consulta');
      api.username = 'other';
      final account = NotesStore(api, '7', storage: storage);
      await account.load();
      expect(account.pending, isEmpty);
      restored.dispose();
      other.dispose();
      account.dispose();
    },
  );
  test(
    'edit sends removals once and preserves time and legacy image; clears only after success',
    () async {
      final api = NotesFakeApi();
      addTearDown(api.close);
      final storage = NotesMemoryStorage();
      final files = FakeNoteFiles();
      final store = NotesStore(
        api,
        '7',
        id: '3',
        storage: storage,
        files: files,
      );
      addTearDown(store.dispose);
      await store.load();
      store.toggleRemoval(8);
      await store.pick();
      api.failure = const ApiException(422);
      expect(await store.save(), false);
      expect(store.pending, hasLength(1));
      expect(files.removed, isEmpty);
      api.failure = null;
      expect(await store.save(), true);
      final fields = api.writes.last['fields'] as Map;
      final values =
          jsonDecode((fields['values'] as List).single as String) as Map;
      expect(fields['remove_attachments'], ['8']);
      expect(values['time'], '2026-11-30T10:00:00');
      expect(values.containsKey('image'), false);
      expect(await storage.read(store.draftKey), isNull);
      expect(files.removed, ['/private/report.pdf']);
    },
  );
  test(
    'uncertain upload keeps draft and blocks another submission, including after restart',
    () async {
      final api = NotesFakeApi()
        ..failure = const ApiException(0, uncertain: true);
      addTearDown(api.close);
      final storage = NotesMemoryStorage();
      final store = NotesStore(
        api,
        '7',
        storage: storage,
        files: FakeNoteFiles(),
      );
      addTearDown(store.dispose);
      await store.load();
      await store.pick();
      expect(await store.save(), false);
      expect(store.uncertain, true);
      expect(await store.save(), false);
      expect(api.writes, hasLength(1));
      final restored = NotesStore(api, '7', storage: storage);
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.uncertain, true);
      expect(await restored.save(), false);
    },
  );
  test(
    'read-only and disabled uploads do not open picker or send writes',
    () async {
      final api = NotesFakeApi()
        ..editable = false
        ..uploads = false;
      addTearDown(api.close);
      final store = NotesStore(
        api,
        '7',
        id: '3',
        storage: NotesMemoryStorage(),
        files: FakeNoteFiles(),
      );
      addTearDown(store.dispose);
      await store.load();
      await store.pick();
      store.toggleTag('Exame');
      store.addTag('Exame');
      expect(store.pending, isEmpty);
      expect(await store.save(), false);
      expect(api.writes, isEmpty);
    },
  );
}
