import 'dart:convert';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';

Map<String, dynamic> eventFixture({String id = '12', DateTime? at}) => {
  'id': id,
  'title': 'Consulta pediátrica',
  'detail': 'Clínica',
  'child': 'Test Child',
  'at': (at ?? DateTime.now().add(const Duration(hours: 2)))
      .toUtc()
      .toIso8601String(),
  'end': null,
};

class EventsFakeApi extends BabyBuddyApi {
  EventsFakeApi() : super('https://example.invalid');
  bool fail = false, loseWrite = false, canAdd = true;
  DateTime? calendarEventAt;
  final writes = <Map<String, dynamic>>[];
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (fail) throw const ApiException(0);
    if (form != null) {
      writes.add(jsonDecode(form['values']!) as Map<String, dynamic>);
      if (loseWrite) throw const ApiException(0, uncertain: true);
      return {'id': 12, 'kind': 'events'};
    }
    if (path == 'dashboard/') return {'children': []};
    if (path == 'workspace/') {
      return {
        'resources': [
          {'kind': 'events', 'can_add': canAdd},
        ],
      };
    }
    if (path.startsWith('calendar/')) {
      return {
        'days': [
          {
            'in_month': true,
            'date': DateTime.now().toIso8601String().split('T').first,
            'events': [eventFixture(at: calendarEventAt)],
            'doses': [],
          },
          {
            'in_month': true,
            'date': DateTime.now()
                .add(const Duration(days: 1))
                .toIso8601String()
                .split('T')
                .first,
            'events': [eventFixture(at: calendarEventAt)],
            'doses': [],
          },
        ],
      };
    }
    if (path.startsWith('countdowns/')) return {'items': [], 'total': 0};
    if (path.startsWith('upcoming/')) {
      return {
        'server_now': DateTime.now().toUtc().toIso8601String(),
        'events': [eventFixture()],
        'doses': [],
      };
    }
    return {
      'can_change': canAdd,
      'fields': [
        for (final key in ['title', 'location', 'notes', 'child'])
          {'name': key, 'value': key == 'child' ? '1' : ''},
        {'name': 'cancelled', 'value': false},
      ],
    };
  }
}
