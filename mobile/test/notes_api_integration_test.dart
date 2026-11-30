import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/notes/notes_store.dart';
import 'support/notes_fakes.dart';

void main() {
  const address = String.fromEnvironment('API_TEST_URL');
  test(
    'isolated Django: scoped category, quoted tags, multipart attachments, download and removal',
    () async {
      final api = BabyBuddyApi(address);
      addTearDown(api.close);
      await api.login('mobile-test', 'mobile-test-only');
      final children = (await api.request('dashboard/'))['children'] as List;
      final child =
          '${children.firstWhere((row) => row['name'] == 'Test Child')['id']}';
      final categoryName =
          'Mobile health ${DateTime.now().microsecondsSinceEpoch}';
      final category = await api.request(
        'workspace/resources/tag-categories/',
        form: {
          'values': jsonEncode({'name': categoryName, 'form_types': 'note'}),
        },
      );
      await api.request(
        'workspace/resources/tags/',
        form: {
          'values': jsonEncode({
            'name': 'Mobile, test $categoryName',
            'color': '#123456',
            'category': category['id'],
          }),
        },
      );
      final directory = await Directory.systemTemp.createTemp('notes-contract');
      addTearDown(() => directory.delete(recursive: true));
      final file = await File(
        '${directory.path}/report.txt',
      ).writeAsString('Synthetic attachment only');
      final note = NotesStore(
        api,
        child,
        storage: NotesMemoryStorage(),
        files: FakeNoteFiles(),
      );
      addTearDown(note.dispose);
      await note.load();
      expect(note.error, isNull);
      expect(
        note.suggestions.any(
          (s) =>
              s['name'] == 'Mobile, test $categoryName' &&
              s['category'] == categoryName,
        ),
        true,
      );
      note.text = 'Mobile attachment contract';
      note.tags = ['Mobile, test $categoryName'];
      note.pending = [
        ApiUpload(
          path: file.path,
          name: 'relatório.txt',
          size: await file.length(),
        ),
      ];
      expect(await note.save(), true, reason: '${note.error}');
      final history = await api.request(
        'workspace/history/?child_id=$child&kind=notes&page=1',
      );
      final row = (history['records'] as List).firstWhere(
        (r) => r['notes'] == 'Mobile attachment contract',
      );
      expect(row['tags'], contains('Mobile, test $categoryName'));
      final id = '${row['id']}'.split(':').last;
      final detail = await api.request('workspace/resources/notes/$id/');
      final attachment = (detail['attachments'] as List).single;
      expect(attachment['name'], 'relatório.txt');
      expect(attachment['is_image'], false);
      final download = '${directory.path}/download';
      await api.downloadAttachment(attachment['url'] as String, download);
      expect(await File(download).readAsString(), 'Synthetic attachment only');
      final edit = NotesStore(
        api,
        child,
        id: id,
        storage: NotesMemoryStorage(),
        files: FakeNoteFiles(),
      );
      addTearDown(edit.dispose);
      await edit.load();
      edit.toggleRemoval(attachment['id'] as int);
      expect(await edit.save(), true);
      expect(
        (await api.request('workspace/resources/notes/$id/'))['attachments'],
        isEmpty,
      );
      final denied = BabyBuddyApi(address);
      addTearDown(denied.close);
      await denied.login('mobile-viewer', 'mobile-viewer-only');
      await expectLater(
        denied.downloadAttachment(
          attachment['url'] as String,
          '${directory.path}/denied',
        ),
        throwsA(isA<ApiException>()),
      );
    },
    skip: address.isEmpty ? 'Requires isolated notes backend on Jatoba' : false,
  );
}
