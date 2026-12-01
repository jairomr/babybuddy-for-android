import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'summary_fakes.dart';
import 'countdown_fakes.dart';

final navigationNow = DateTime(2026, 12, 1, 12);
Map<String, dynamic> activityDefinition(int id, String name) => {
  'id': id,
  'revision_id': id,
  'name': name,
  'category_name': 'Brincadeiras',
  'areas': [],
  'guidance': {},
  'archived': false,
  'category_archived': false,
};

class NavigationApi extends SummaryFakeApi {
  final definitions = [
    activityDefinition(1, 'Leitura'),
    activityDefinition(2, 'Música'),
  ];
  final active = <Map<String, dynamic>>[];
  final starts = <Map<String, dynamic>>[];
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path == 'dashboard/') {
      return {
        'children': [
          {'id': 7, 'name': 'Criança de teste', 'birth_date': '2026-08-01'},
          {'id': 8, 'name': 'Outra criança', 'birth_date': '2026-11-30'},
        ],
      };
    }
    if (path.startsWith('workspace/resources/treatments/')) {
      return {'count': 0, 'page_size': 20, 'rows': []};
    }
    if (path.startsWith('workspace/forms/events/')) {
      return {
        'can_change': true,
        'fields': [
          for (final key in ['title', 'location', 'notes', 'child'])
            {'name': key, 'value': key == 'child' ? '7' : ''},
          {'name': 'cancelled', 'value': false},
        ],
      };
    }
    if (path == 'workspace/') {
      return {
        'resources': [
          {'kind': 'events', 'can_add': true},
        ],
      };
    }
    if (path.startsWith('calendar/')) {
      return {
        'days': [
          {
            'in_month': true,
            'doses': [],
            'events': [
              {
                'id': '1',
                'title': 'Consulta pediátrica',
                'detail': 'Clínica',
                'at': navigationNow
                    .add(const Duration(minutes: 45))
                    .toIso8601String(),
                'end': null,
              },
            ],
          },
        ],
      };
    }
    if (path.startsWith('milestones/')) {
      return {'birth_date': '2026-08-01', 'can_mark': true, 'items': []};
    }
    if (path == 'custom-activities/') {
      return {
        'permissions': {
          'entries': {'view': true, 'add': true, 'change': true},
          'definitions': {'add': true},
        },
        'definitions': definitions,
        'categories': [
          {'id': 1, 'name': 'Brincadeiras', 'archived': false},
        ],
        'areas': [],
      };
    }
    if (path == 'custom-activities/definitions/') {
      definitions.add(
        activityDefinition(definitions.length + 1, json!['name'] as String),
      );
      return definitions.last;
    }
    if (path.startsWith('custom-activities/entries/')) {
      return {
        'items': path.contains('status=running') ? active : [],
        'total': path.contains('status=running') ? active.length : 0,
        'server_now': navigationNow.toIso8601String(),
      };
    }
    if (path == 'custom-activities/start/') {
      starts.add(json!);
      final definition = definitions.firstWhere(
        (r) => r['revision_id'] == json['revision_id'],
      );
      final row = {
        'id': active.length + 1,
        'version': 1,
        'name': definition['name'],
        'category_name': 'Brincadeiras',
        'started_at': navigationNow.toIso8601String(),
        'ended_at': null,
        'fields': [],
        'answers': {},
      };
      active.add(row);
      return row;
    }
    return super.request(path, json: json, form: form);
  }
}

class NavigationMemoryStorage extends CountdownMemoryStorage {
  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

class NavigationCare extends ApiCareStore {
  NavigationCare(super.api) : super(storage: NavigationMemoryStorage());
  @override
  DateTime get serverNow => navigationNow;
  @override
  Future<void> reload() async {
    notifyListeners();
  }

  @override
  List<CareEntry> get entries => [
    CareEntry(
      childId: childId,
      kind: CareKind.note,
      time: navigationNow.subtract(const Duration(hours: 1)),
      notes: 'Registro de teste',
    ),
  ];
}
