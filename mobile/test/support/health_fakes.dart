import 'dart:async';
import 'dart:convert';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/health/health_kind.dart';
import 'navigation_fakes.dart';

final healthNow = DateTime.utc(2026, 12, 2, 12);

class HealthFakeApi extends NavigationApi {
  bool healthAdd = true, healthView = true, healthSupported = true;
  bool emptyHealth = false;
  bool showWeightEstimate = false;
  String healthUnit = 'kg';
  Object? healthFailure, writeFailure;
  Completer<void>? healthPending;
  final healthWrites = <Map<String, dynamic>>[];
  final healthReads = <String>[];
  Map<String, dynamic> field(
    String name,
    String type, {
    dynamic value = '',
    bool required = false,
    List<Map<String, dynamic>> options = const [],
  }) => {
    'name': name,
    'type': type,
    'value': value,
    'required': required,
    'disabled': false,
    'label': name,
    'options': options,
  };
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (form != null && path.startsWith('workspace/resources/')) {
      healthWrites.add(jsonDecode(form['values']!) as Map<String, dynamic>);
      await healthPending?.future;
      if (writeFailure != null) throw writeFailure!;
      return {'id': 42, 'kind': path.split('/')[2]};
    }
    healthReads.add(path);
    if (path.startsWith('upcoming/?')) {
      return {'server_now': healthNow.toIso8601String(), 'doses': []};
    }
    if (path.startsWith('workspace/resources/timers/?')) {
      return {'count': 0, 'page_size': 20, 'rows': []};
    }
    if (healthFailure != null &&
        (path == 'workspace/' ||
            path.startsWith('workspace/resources/') ||
            path.startsWith('workspace/forms/'))) {
      throw healthFailure!;
    }
    if (path == 'workspace/') {
      final result = await super.request(path);
      return {
        ...result,
        'resources': [
          ...result['resources'] as List,
          if (healthSupported)
            for (final kind in HealthKind.values)
              {
                'kind': kind.resource,
                'can_add': healthAdd,
                'can_view': healthView,
              },
        ],
      };
    }
    final resource = path.split('/').length > 2 ? path.split('/')[2] : '';
    final kind = HealthKind.fromResource(resource);
    if (path.startsWith('workspace/forms/') && kind != null) {
      if (!healthAdd) throw const ApiException(403);
      return {
        'can_change': true,
        'fields': [
          field('child', 'child-choice', value: '7', required: true),
          field(
            kind.field,
            kind.isMetric ? 'number' : 'radio',
            required: true,
            options: kind.isMetric
                ? []
                : [
                    {'value': '', 'label': '--------'},
                    {'value': '1', 'label': 'Febre'},
                    {'value': '2', 'label': 'Refluxo'},
                  ],
          ),
          field(
            kind.timeField,
            kind.hasTime ? 'datetime-local' : 'date',
            required: true,
          ),
          if (kind == HealthKind.incident)
            field(
              'intensity',
              'radio',
              options: [
                {'value': '', 'label': 'Não informada'},
                {'value': 'mild', 'label': 'Leve'},
                {'value': 'moderate', 'label': 'Moderada'},
                {'value': 'severe', 'label': 'Intensa'},
              ],
            ),
          if (kind == HealthKind.weight) field('measured_time', 'time'),
          if (kind.isMetric && kind != HealthKind.bmi)
            field(
              'unit',
              'hidden',
              value: kind == HealthKind.weight
                  ? healthUnit
                  : kind == HealthKind.temperature
                  ? 'C'
                  : 'cm',
              required: true,
            ),
          field('notes', 'textarea'),
        ],
      };
    }
    if (path.startsWith('workspace/resources/') && kind != null) {
      final page =
          int.tryParse(Uri.parse(path).queryParameters['page'] ?? '') ?? 1;
      return {
        'count': emptyHealth ? 0 : 3,
        'page_size': 2,
        'rows': [
          if (!emptyHealth)
            for (final id in (page == 1 ? [3, 2] : [1]))
              {
                'id': id,
                'kind': kind.resource,
                'at': kind.hasTime ? '2026-12-02T10:00:00Z' : '2026-12-01',
                'notes': kind == HealthKind.incident
                    ? 'Observação de teste'
                    : '',
                'details': [
                  {
                    'label': kind.field,
                    'value': switch (kind) {
                      HealthKind.incident => 'Refluxo',
                      HealthKind.weight => '6,2 kg',
                      HealthKind.height => '62 cm',
                      HealthKind.head => '41 cm',
                      HealthKind.temperature => '36,6 °C',
                      HealthKind.bmi => '16,1',
                    },
                  },
                ],
              },
        ],
      };
    }
    if (path.startsWith('reports/')) {
      return {
        if (showWeightEstimate && path.startsWith('reports/weight/'))
          'insights': [
            {
              'kind': 'weight',
              'title': 'Peso',
              'paragraphs': <String>[],
              'metrics': [
                {
                  'label': 'Última medição',
                  'value': '3,45 kg',
                  'detail': '03/12/2026',
                },
                {
                  'label': 'Peso estimado',
                  'value': '3,53 kg',
                  'detail': '05/12/2026',
                },
              ],
            },
          ],
        'data': [
          {
            'name': 'Peso (kg)',
            'x': ['2026-10-01', '2026-11-01', '2026-12-01'],
            'y': [4.1, 5.2, 6.2],
          },
        ],
        'layout': {
          'yaxis': {
            'title': {'text': 'kg'},
          },
        },
        'unconverted': [],
      };
    }
    return super.request(path, json: json, form: form);
  }
}
