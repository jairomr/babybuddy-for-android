import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/alerts/today_alerts_panel.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/test_care_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/app.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/alerts/today_alerts_store.dart';
import 'support/summary_fakes.dart';

class AlertsApi extends SummaryFakeApi {
  List<Map<String, dynamic>> diaperRows = [];
  bool taken = false;
  final months = <int>[];
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (this.fail) throw const ApiException(0);
    if (path == 'diaper-inventory/alerts/') return {'alerts': diaperRows};
    if (path == 'dashboard/') {
      return {
        'children': [
          {
            'id': 7,
            'name': 'Test',
            'feeding_interval_minutes': 120,
            'diaper_daily_target': 12,
          },
        ],
      };
    }
    if (path.startsWith('workspace/resources/treatments/')) {
      return {
        'count': 2,
        'page_size': 1,
        'rows': [
          {
            'at': path.endsWith('page=1')
                ? '2026-11-10T08:00:00Z'
                : '2026-10-10T08:00:00Z',
          },
        ],
      };
    }
    if (path.startsWith('calendar/')) {
      final month = int.parse(Uri.parse(path).queryParameters['month']!);
      months.add(month);
      return {
        'days': [
          {
            'in_month': true,
            'doses': [
              {
                'id': 'old-$month',
                'at': '2026-${month.toString().padLeft(2, '0')}-10T08:00:00Z',
                'title': 'Medicine',
                'detail': '1 mL',
                'treatment_id': 1,
                'signature': 'sig',
                'can_confirm': true,
                'taken_at': taken ? '2026-11-30T11:00:00Z' : null,
              },
            ],
          },
        ],
      };
    }
    return super.request(path, json: json, form: form);
  }
}

void main() {
  test('15-minute boundary, taken state, child and previous day', () {
    final now = DateTime(2026, 12, 1, 0, 5);
    ScheduledDose dose(DateTime at, {String child = '7', DateTime? taken}) =>
        ScheduledDose(
          id: '$at',
          childId: child,
          scheduledAt: at,
          takenAt: taken,
        );
    expect(
      doseNeedsAttention(dose(now.add(const Duration(minutes: 15))), '7', now),
      true,
    );
    expect(
      doseNeedsAttention(
        dose(now.add(const Duration(minutes: 15, seconds: 1))),
        '7',
        now,
      ),
      false,
    );
    expect(
      doseNeedsAttention(
        dose(now.subtract(const Duration(days: 40))),
        '7',
        now,
      ),
      true,
    );
    expect(doseNeedsAttention(dose(now, taken: now), '7', now), false);
    expect(doseNeedsAttention(dose(now, child: '8'), '7', now), false);
    expect(
      intervalExpired(now.subtract(const Duration(minutes: 120)), 120, now),
      false,
    );
    expect(
      intervalExpired(
        now.subtract(const Duration(minutes: 120, seconds: 1)),
        120,
        now,
      ),
      true,
    );
    expect(intervalExpired(null, 120, now), false);
    expect(
      intervalExpired(now.subtract(const Duration(days: 1)), null, now),
      false,
    );
  });
  test(
    'reads all treatment pages and old months; confirmed doses disappear, failure retains cards',
    () async {
      final api = AlertsApi();
      addTearDown(api.close);
      final store = TodayAlertsStore(api, '7', clock: () => summaryNow);
      addTearDown(store.dispose);
      await store.refresh();
      expect(store.error, isNull);
      expect(api.months, containsAll([10, 11, 12]));
      expect(store.doses, hasLength(5));
      expect(store.latest['feeding'], DateTime(2026, 11, 30, 8, 15));
      expect(store.intervals['diaperMinutes'], 120);
      api.fail = true;
      await store.refresh();
      expect(store.doses, hasLength(5));
      api.fail = false;
      api.taken = true;
      await store.refresh();
      expect(store.doses, isEmpty);
    },
  );
  test(
    'diaper alerts remain through refresh and failures until the server resolves the episode',
    () async {
      final api = AlertsApi();
      final store = TodayAlertsStore(api, '7', clock: () => summaryNow);
      api.diaperRows = [
        {'key': 'diaper:7:1', 'child_id': 7, 'title': 'Stock', 'body': 'Low'},
        {'key': 'diaper:8:1', 'child_id': 8, 'title': 'Other', 'body': 'Low'},
      ];
      await store.refresh();
      expect(store.diaperAlerts, hasLength(1));
      await store.refresh();
      expect(store.diaperAlerts.single['key'], 'diaper:7:1');
      api.fail = true;
      await store.refresh();
      expect(store.diaperAlerts, hasLength(1));
      api.fail = false;
      api.diaperRows = [];
      await store.refresh();
      expect(store.diaperAlerts, isEmpty);
      store.dispose();
      api.close();
    },
  );
  testWidgets(
    'Today displays the current child stock episode and removes it after replenishment',
    (tester) async {
      final api = AlertsApi()
        ..diaperRows = [
          {
            'key': 'diaper:7:1',
            'child_id': 7,
            'title': 'Diaper inventory',
            'body': 'Size P: three days',
          },
        ];
      final care = ApiCareStore(api, deviceClock: () => summaryNow)
        ..childId = '7';
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(child: TodayAlertsPanel(care: care)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Size P: three days'), findsOneWidget);
      api.diaperRows = [];
      await tester.tap(find.byIcon(Icons.refresh).first);
      await tester.pumpAndSettle();
      expect(find.text('Size P: three days'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      care.dispose();
      api.close();
    },
  );
  testWidgets(
    'Today shows eligible doses at top and removes a confirmed card; medication tab keeps all',
    (tester) async {
      final now = DateTime(2026, 12, 1, 12);
      final care = TestCareStore(clock: () => now)..doses.clear();
      addTearDown(care.dispose);
      care.doses.addAll([
        ScheduledDose(
          id: 'soon',
          childId: care.childId,
          scheduledAt: now.add(const Duration(minutes: 15)),
          title: 'Soon',
        ),
        ScheduledDose(
          id: 'later',
          childId: care.childId,
          scheduledAt: now.add(const Duration(hours: 1)),
          title: 'Later',
        ),
      ]);
      await tester.pumpWidget(
        BabyBuddyApp(store: care, initialLocale: const Locale('pt')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Alertas'), findsOneWidget);
      expect(find.text('Soon'), findsOneWidget);
      expect(find.text('Later'), findsNothing);
      expect(find.text('Remédios de hoje'), findsNothing);
      expect(find.text('Ver marcos'), findsNothing);
      expect(
        tester.getTopLeft(find.byKey(const Key('today-alerts'))).dy,
        lessThan(450),
      );
      await care.confirmDose(care.doses.first, allowEarly: true);
      await tester.pumpAndSettle();
      expect(find.text('Soon'), findsNothing);
      await tester.tap(find.widgetWithText(NavigationDestination, 'Remédios'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Later'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Later'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
