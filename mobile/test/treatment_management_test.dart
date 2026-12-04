import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';
import 'package:babybuddy_mobile/features/care/journal_record_editor.dart';
import 'package:babybuddy_mobile/features/medications/treatment_store.dart';
import 'package:babybuddy_mobile/features/medications/treatment_screen.dart';
import 'package:babybuddy_mobile/features/medications/treatment_fields.dart';
import 'package:babybuddy_mobile/features/medications/dose_card.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'diaper_cream_test.dart' show DiaperApi;
import 'support/bath_fakes.dart';
import 'support/reminder_channel.dart';

class TreatmentApi extends DiaperApi {
  bool failList = false, failToggle = false, includeDose = false;
  final requests = <(String, Map<String, dynamic>)>[];
  final rows = <Map<String, dynamic>>[
    {
      'id': 1,
      'name': 'Manual medicine',
      'detail': 'Instructions',
      'mode': 'manual',
      'active': true,
      'end': null,
      'signature': 'v',
      'can_change': true,
      'can_record': true,
    },
    {
      'id': 2,
      'name': 'Conditional',
      'detail': '',
      'mode': 'when_needed',
      'active': false,
      'end': '2027-01-01T00:00:00Z',
      'signature': 'v',
      'can_change': false,
      'can_record': false,
    },
  ];
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path.startsWith('upcoming/') && includeDose) {
      return {
        'server_now': bathNow.toIso8601String(),
        'doses': [
          {
            'id': 'scheduled:2',
            'at': bathNow.toIso8601String(),
            'title': 'Conditional',
            'detail': '',
            'treatment_id': 2,
            'signature': 'v',
            'can_confirm': true,
            'can_skip': true,
            'as_needed': true,
            'unscheduled': false,
          },
        ],
      };
    }
    if (path.startsWith('treatments/?')) {
      if (failList) throw const ApiException(403);
      return {'items': rows, 'can_add': true};
    }
    if (path.endsWith('/activation/')) {
      if (failToggle) throw const ApiException(409);
      requests.add((path, json!));
      rows[0]['active'] = json['active'];
      return rows[0];
    }
    if (path.endsWith('/record/') || path.endsWith('/confirm/')) {
      requests.add((path, json!));
      return {'taken_at': bathNow.toIso8601String(), 'medication_id': 9};
    }
    if (path.startsWith('workspace/forms/treatments/') ||
        (path.startsWith('workspace/resources/treatments/') && form == null)) {
      final editing = path.startsWith('workspace/resources/');
      return {
        'id': editing ? 1 : null,
        'kind': 'treatments',
        'can_change': true,
        'fields': [
          for (final entry in {
            'child': '7',
            'name': 'Manual medicine',
            'dosage': '1',
            'dosage_unit': 'ml',
            'start': editing ? '2026-01-01T00:00:00' : '',
            'time_zone': 'UTC',
            'interval_value': '',
            'interval_unit': 'hours',
            'daily_times': '',
          }.entries)
            {
              'name': entry.key,
              'label': entry.key,
              'value': entry.value,
              'type': entry.key == 'start' ? 'datetime-local' : 'text',
              'required': false,
              'disabled': false,
            },
          {
            'name': 'schedule_mode',
            'label': 'Mode',
            'type': 'radio',
            'value': 'manual',
            'options': [
              {'value': 'manual', 'label': 'Manual'},
              {'value': 'when_needed', 'label': 'Conditional'},
              {'value': 'scheduled', 'label': 'Scheduled'},
            ],
          },
        ],
      };
    }
    return super.request(path, json: json, form: form);
  }
}

class ReloadCare extends ApiCareStore {
  ReloadCare(super.api) : super(storage: BathMemoryStorage());
  Object? reloadFailure;
  @override
  Future<void> reload() async {
    if (reloadFailure != null) throw reloadFailure!;
  }
}

void main() {
  mockReminderChannel();
  test(
    'active conditional reminders are planned and inactive treatments leave no alarms',
    () {
      final agenda = <String, dynamic>{
        'server_now': bathNow.toIso8601String(),
        'events': [],
        'doses': [
          {
            'id': '1:future',
            'at': bathNow.add(const Duration(hours: 6)).toIso8601String(),
            'title': 'Test',
            'child': 'Test',
            'detail': 'Only if needed',
            'as_needed': true,
          },
        ],
      };
      expect(
        reminderPlan(agenda, scope: 'test', deviceNow: bathNow),
        hasLength(1),
      );
      agenda['doses'] = [];
      expect(reminderPlan(agenda, scope: 'test', deviceNow: bathNow), isEmpty);
    },
  );
  Widget app(Widget home) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
  testWidgets('conditional alerts never describe an optional dose as overdue', (
    tester,
  ) async {
    final api = TreatmentApi();
    addTearDown(api.close);
    final care = ReloadCare(api);
    addTearDown(care.dispose);
    await tester.pumpWidget(
      app(
        Scaffold(
          body: DoseCard(
            store: care,
            alert: true,
            dose: ScheduledDose(
              id: 'conditional',
              childId: '7',
              scheduledAt: bathNow,
              asNeeded: true,
              canConfirm: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Reminder: only if needed'), findsNWidgets(2));
    expect(find.textContaining('Overdue'), findsNothing);
  });
  test('field modes clear schedules only when requested', () {
    expect(treatmentFieldVisible('start', {'schedule_mode': 'manual'}), false);
    expect(treatmentFieldVisible('name', {'schedule_mode': 'manual'}), true);
    expect(
      treatmentFieldVisible('daily_times', {'schedule_mode': 'when_needed'}),
      false,
    );
    expect(treatmentFieldVisible('daily_times', {}), true);
    for (final mode in ['manual', 'when_needed', 'scheduled']) {
      final values = <String, dynamic>{
        'schedule_mode': mode,
        'interval_value': '6',
        'daily_times': '08:00',
      };
      normalizeTreatmentValues(values);
      expect(values['daily_times'], mode == 'scheduled' ? '08:00' : '');
      if (mode == 'manual') expect(values['interval_minutes'], isNull);
    }
  });
  test(
    'activation sync failures stay visible and manual confirmations use persisted keys',
    () async {
      final api = TreatmentApi();
      addTearDown(api.close);
      final care = ReloadCare(api)..childId = '7';
      addTearDown(care.dispose);
      final store = TreatmentStore(care);
      await store.load();
      await store.activate(store.items.first);
      expect(api.rows.first['active'], false);
      care.reminders.error = const ApiException(500);
      await expectLater(
        store.activate(store.items.first),
        throwsA(isA<ApiException>()),
      );
      expect(api.rows.first['active'], true);
      final real = ApiCareStore(api, storage: BathMemoryStorage());
      addTearDown(real.dispose);
      await real.initialize();
      final dose = TreatmentStore(real).dose(api.rows.first);
      await real.confirmDose(dose);
      final payload = api.requests.last;
      expect(payload.$1, 'treatments/1/record/');
      expect(payload.$2.containsKey('scheduled_at'), false);
      expect(dose.takenAt, isNotNull);
      api.includeDose = true;
      await real.reload();
      expect(real.doses.single.asNeeded, true);
      expect(real.doses.single.unscheduled, false);
      await real.confirmDose(real.doses.single);
      expect(api.requests.last.$1, 'treatments/2/confirm/');
      expect(api.requests.last.$2['scheduled_at'], bathNow.toIso8601String());
    },
  );
  testWidgets('treatment cards keep clear gaps around content and actions', (
    tester,
  ) async {
    final api = TreatmentApi();
    addTearDown(api.close);
    final care = ReloadCare(api)..childId = '7';
    addTearDown(care.dispose);
    await tester.pumpWidget(app(TreatmentScreen(store: TreatmentStore(care))));
    await tester.pumpAndSettle();
    final cards = find.byType(Card);
    final first = tester.getRect(
      find
          .descendant(
            of: cards.first,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Padding &&
                  widget.padding == const EdgeInsets.all(16),
            ),
          )
          .first,
    );
    final second = tester.getRect(
      find
          .descendant(
            of: cards.at(1),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Padding &&
                  widget.padding == const EdgeInsets.all(16),
            ),
          )
          .first,
    );
    final create = tester.getRect(
      find.ancestor(
        of: find.text('New treatment'),
        matching: find.byWidgetPredicate((widget) => widget is FilledButton),
      ),
    );
    expect(first.top - create.bottom, greaterThanOrEqualTo(16));
    expect(second.top - first.bottom, greaterThanOrEqualTo(12));
    final actions = find.descendant(
      of: cards.first,
      matching: find.byType(Wrap),
    );
    final end = tester.getRect(find.text('No end date'));
    expect(tester.getRect(actions).top - end.bottom, greaterThanOrEqualTo(12));
    expect(tester.takeException(), isNull);
  });
  testWidgets('treatments load, retry, toggle and open manual recording', (
    tester,
  ) async {
    final api = TreatmentApi()..failList = true;
    addTearDown(api.close);
    final care = ReloadCare(api)..childId = '7';
    addTearDown(care.dispose);
    final store = TreatmentStore(care);
    await tester.pumpWidget(app(TreatmentScreen(store: store)));
    await tester.pumpAndSettle();
    api.failList = false;
    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();
    expect(find.text('No end date'), findsOneWidget);
    expect(find.text('Reminder: only if needed'), findsOneWidget);
    api.failToggle = true;
    await tester.tap(find.text('Deactivate'));
    await tester.pumpAndSettle();
    api.failToggle = false;
    await tester.tap(find.text('Deactivate'));
    await tester.pumpAndSettle();
    expect(find.text('Activate'), findsOneWidget);
    await tester.tap(find.text('Activate'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Given now'));
    await tester.pumpAndSettle();
    expect(find.byType(DoseCard), findsOneWidget);
    expect(find.text('Record only, without reminders'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('New treatment'));
    await tester.pumpAndSettle();
    expect(find.byType(JournalRecordEditor), findsOneWidget);
    expect(find.text('daily_times'), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('journal-save-edit')));
    await tester.tap(find.byKey(const Key('journal-save-edit')));
    await tester.pumpAndSettle();
    expect(api.writes.last['schedule_mode'], 'manual');
    expect(api.writes.last['interval_value'], '');
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'name'),
      'Updated',
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('journal-save-edit')));
    await tester.tap(find.byKey(const Key('journal-save-edit')));
    await tester.pumpAndSettle();
    expect(api.writes.last['name'], 'Updated');
    care.reloadFailure = const ApiException(500);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Refresh'), findsOneWidget);
  });
}
