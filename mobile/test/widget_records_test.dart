import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/home_widgets/widget_records.dart';
import 'package:babybuddy_mobile/features/home_widgets/home_widgets.dart';
import 'package:babybuddy_mobile/features/home_widgets/widget_action.dart';
import 'package:babybuddy_mobile/features/reminders/care_gap_store.dart';
import 'widget_action_test.dart' show WidgetApi;

class HistoryWidgetApi extends WidgetApi {
  final historyPages = <String>[];
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, String>? form,
    Map<String, dynamic>? json,
  }) async {
    if (path == 'dashboard/') {
      return {
        'children': [
          {
            'id': 1,
            'name': 'Test',
            'feeding_interval_minutes': 120,
            'diaper_daily_target': 8,
            'diaper_interval_minutes': 10,
          },
        ],
      };
    }
    if (path.startsWith('activity-charts/')) {
      return {
        'activities': [
          {
            'kind': 'feedings',
            'end_at': '2026-12-01T09:10:00Z',
            'ongoing': false,
          },
          {
            'kind': 'feedings',
            'end_at': '2026-12-01T09:59:00Z',
            'ongoing': true,
          },
        ],
      };
    }
    if (path.startsWith('workspace/history/')) {
      historyPages.add(path);
      return {
        'count': 2,
        'page_size': 1,
        'records': [
          if (path.endsWith('page=1'))
            {'kind': 'changes', 'child_id': 2, 'at': '2026-12-01T09:58:00Z'}
          else
            {'kind': 'changes', 'child_id': 1, 'at': '2026-12-01T08:45:00Z'},
        ],
      };
    }
    return super.request(path, form: form, json: json);
  }
}

void main() {
  test(
    'last completed care and profile intervals project independently of running timers',
    () async {
      final api = HistoryWidgetApi();
      addTearDown(api.close);
      final profile = childGapSettings({
        'feeding_interval_minutes': 120,
        'diaper_daily_target': 8,
        'diaper_interval_minutes': 10,
      });
      final data = await widgetRecords(
        api,
        '1',
        DateTime.parse('2026-12-01T10:00:00Z'),
        profile,
      );
      expect(
        data['feedingLast'],
        DateTime.parse('2026-12-01T09:10:00Z').millisecondsSinceEpoch,
      );
      expect(
        data['diaperLast'],
        DateTime.parse('2026-12-01T08:45:00Z').millisecondsSinceEpoch,
      );
      expect(data['feedingMinutes'], 120);
      expect(data['diaperMinutes'], 180);
      expect(api.historyPages, hasLength(2));
      expect(api.writes, isEmpty);
      final file = File('build/widget-palettes.json');
      await file.parent.create(recursive: true);
      await file.writeAsString(
        jsonEncode({
          'lightPalette': HomeWidgets.palette(Brightness.light),
          'darkPalette': HomeWidgets.palette(Brightness.dark),
        }),
      );
    },
  );
  test(
    'refresh diaper widget reads actual history and never creates a timer',
    () async {
      final api = HistoryWidgetApi();
      addTearDown(api.close);
      final result = await WidgetAction(api).execute({
        'scope': '${api.base}|parent',
        'child': '1',
        'operation': 'refresh',
        'action': 'diaper',
      });
      expect((result['records'] as Map)['diaperMinutes'], 180);
      expect(api.writes, isEmpty);
      expect(result.containsKey('startedAt'), false);
    },
  );
}
