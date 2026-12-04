import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/notes/note_files.dart';
import 'countdown_fakes.dart';

class NotesMemoryStorage extends CountdownMemoryStorage {
  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

class FakeNoteFiles extends NoteFiles {
  List<ApiUpload> selection = [
    const ApiUpload(path: '/private/report.pdf', name: 'report.pdf', size: 20),
  ];
  final removed = <String>[];
  @override
  Future<List<ApiUpload>> pick() async => selection;
  @override
  Future<void> remove(ApiUpload file) async {
    removed.add(file.path);
  }
}

class NotesFakeApi extends BabyBuddyApi {
  NotesFakeApi() : super('https://notes.example.invalid') {
    username = 'fixture';
  }
  bool editable = true, uploads = true;
  ApiException? failure;
  final writes = <Map<String, dynamic>>[];
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async => {
    'can_change': editable,
    'uploads_enabled': uploads,
    'fields': [
      {'name': 'child', 'type': 'select', 'value': '7'},
      {'name': 'note', 'type': 'textarea', 'value': 'Consulta'},
      {
        'name': 'time',
        'type': 'datetime-local',
        'value': '2026-11-30T10:00:00',
      },
      {
        'name': 'image',
        'type': 'file',
        'value': 'legacy.jpg',
        'file_url': '/media/legacy.jpg',
      },
      {
        'name': 'tags',
        'type': 'tags',
        'value': '"Pediatra, retorno"',
        'suggestions': [
          {
            'name': 'Consulta',
            'color': '#287c55',
            'category': 'Saúde',
            'category_id': 1,
          },
          {
            'name': 'Exame',
            'color': '#9868bb',
            'category': 'Saúde',
            'category_id': 1,
          },
          {'name': 'Rotina', 'color': '#abc123', 'category': ''},
        ],
      },
    ],
    'attachments': path.contains('resources')
        ? [
            {
              'id': 8,
              'name': 'receita.pdf',
              'size': 1024,
              'is_image': false,
              'url': '/api/v2/notes/3/attachments/8/',
            },
          ]
        : [],
  };
  @override
  Future<Map<String, dynamic>> multipart(
    String path, {
    required Map<String, List<String>> fields,
    required List<ApiUpload> files,
    String fileField = 'attachments',
  }) async {
    writes.add({
      'path': path,
      'fields': fields,
      'files': List<ApiUpload>.from(files),
    });
    if (failure != null) throw failure!;
    return {'id': 3, 'kind': 'notes'};
  }
}
