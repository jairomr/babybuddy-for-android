import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/events/events_store.dart';
import 'package:babybuddy_mobile/features/events/events_screen.dart';
import 'package:babybuddy_mobile/features/alerts/today_alerts_store.dart';
import 'package:babybuddy_mobile/features/care/child_age.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/events_fakes.dart';
import 'support/countdown_fakes.dart';
import 'support/reminder_channel.dart';
import 'events_test.dart' show app;

Map<String, dynamic> calendarRow(String id, DateTime at, {DateTime? end}) => {
  'id': id,
  'title': 'Event $id',
  'detail': 'Test location',
  'at': at.toIso8601String(),
  'end': end?.toIso8601String(),
};

class WeekApi extends EventsFakeApi {
  List<Map<String, dynamic>> rows = [];
  final months = <String>[];
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (this.fail) throw const ApiException(503);
    if (path.startsWith('calendar/')) {
      months.add(path);
      return {
        'days': [
          {'in_month': true, 'events': rows, 'doses': []},
        ],
      };
    }
    return super.request(path, json: json, form: form);
  }
}

class EventAlertApi extends WeekApi {
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path == 'dashboard/') {
      return {
        'children': [
          {'id': 1},
        ],
      };
    }
    if (path.startsWith('workspace/resources/treatments/')) {
      throw const ApiException(403);
    }
    return super.request(path, json: json, form: form);
  }
}

void main() {
  mockReminderChannel();
  test(
    'calendar age handles month end, leap birthdays, future and missing birth',
    () async {
      expect(childAge(null, DateTime(2026)), isNull);
      expect(childAge(DateTime(2027), DateTime(2026)), isNull);
      expect(childAge(DateTime(2026, 1, 31), DateTime(2026, 2, 28)), (
        years: 0,
        months: 1,
        days: 0,
      ));
      expect(childAge(DateTime(2024, 2, 29), DateTime(2025, 2, 28)), (
        years: 1,
        months: 0,
        days: 0,
      ));
      expect(childAge(DateTime(2026, 11, 30), DateTime(2026, 12, 1)), (
        years: 0,
        months: 0,
        days: 1,
      ));
      final l = await AppLocalizations.delegate.load(const Locale('pt'));
      expect(
        childAgeLabel(DateTime(2026, 1, 31), DateTime(2026, 2, 28), l),
        '1 mês',
      );
      expect(
        childAgeLabel(DateTime(2026, 12, 1), DateTime(2026, 12, 1), l),
        '0 dias',
      );
    },
  );
  test(
    'week spans months, deduplicates overlapping events and preserves data on failure',
    () async {
      final api = WeekApi()
        ..rows = [
          calendarRow(
            'overlap',
            DateTime(2026, 11, 29, 12),
            end: DateTime(2026, 12, 2, 12),
          ),
          calendarRow('inside', DateTime(2026, 12, 6, 12)),
          calendarRow('outside', DateTime(2026, 12, 7)),
        ];
      addTearDown(api.close);
      final store = EventsStore(api, '1');
      await store.loadWeek(DateTime(2026, 12, 1));
      expect(api.months, hasLength(2));
      expect(store.entries.map((e) => e.id), ['overlap', 'inside']);
      expect(eventOccursOn(store.entries.first, DateTime(2026, 12, 1)), true);
      expect(eventOccursOn(store.entries.first, DateTime(2026, 12, 3)), false);
      api.fail = true;
      await expectLater(
        store.loadWeek(DateTime(2026, 12, 8)),
        throwsA(isA<ApiException>()),
      );
      expect(store.entries, hasLength(2));
    },
  );
  test(
    'events enter alerts one hour before, expire at end or local midnight',
    () {
      final at = DateTime(2026, 12, 1, 12);
      final event = CalendarEntry(
        calendarRow('1', at, end: at.add(const Duration(hours: 2))),
        medication: false,
      );
      expect(
        eventNeedsAttention(
          event,
          at.subtract(const Duration(hours: 1, seconds: 1)),
        ),
        false,
      );
      expect(
        eventNeedsAttention(event, at.subtract(const Duration(hours: 1))),
        true,
      );
      expect(
        eventNeedsAttention(event, at.add(const Duration(hours: 2))),
        false,
      );
      final open = CalendarEntry(calendarRow('2', at), medication: false);
      expect(eventNeedsAttention(open, DateTime(2026, 12, 1, 23, 59)), true);
      expect(eventNeedsAttention(open, DateTime(2026, 12, 2)), false);
    },
  );
  test(
    'events work without treatment permission and cross midnight/month boundary',
    () async {
      final now = DateTime(2026, 12, 31, 23, 30);
      final api = EventAlertApi()
        ..rows = [calendarRow('newyear', DateTime(2027, 1, 1, 0, 15))];
      addTearDown(api.close);
      final store = TodayAlertsStore(api, '1', clock: () => now);
      addTearDown(store.dispose);
      await store.refresh();
      expect(store.error, isNull);
      expect(store.doses, isEmpty);
      expect(store.events, hasLength(1));
      expect(eventNeedsAttention(store.events.single, now), true);
      expect(api.months, hasLength(2));
      api.rows.clear();
      await store.refresh();
      expect(store.events, isEmpty);
    },
  );
  testWidgets(
    'weekly navigation preselects the event date and preserves selected child',
    (tester) async {
      final api = WeekApi();
      addTearDown(api.close);
      final store = EventsStore(api, '1');
      await tester.pumpWidget(
        app(
          EventsScreen(
            store: store,
            reminders: ReminderService(api, storage: CountdownMemoryStorage()),
            childName: 'Test',
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Próxima semana'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Novo evento'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('event-title')), 'Next week');
      await tester.ensureVisible(find.text('Salvar evento'));
      await tester.tap(find.text('Salvar evento'));
      await tester.pumpAndSettle();
      final saved = DateTime.parse(
        api.writes.single['start'] as String,
      ).toLocal();
      final expected = DateTime.now().add(const Duration(days: 7));
      expect(
        (saved.year, saved.month, saved.day),
        (expected.year, expected.month, expected.day),
      );
      expect(api.writes.single['child'], '1');
    },
  );
}
