import 'support/test_care_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/medications/dose_card.dart';
import 'package:babybuddy_mobile/features/alerts/today_alerts_store.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/countdown_fakes.dart';

final skipNow = DateTime.utc(2026, 12, 1, 12);
ScheduledDose skipFixture({bool allowed = true}) => ScheduledDose(
  id: '1:old',
  childId: '1',
  treatmentId: 1,
  scheduledAt: skipNow.subtract(const Duration(hours: 1)),
  title: 'Synthetic medicine',
  detail: '1 ml',
  signature: 'version',
  canSkip: allowed,
);

class SkipApi extends BabyBuddyApi {
  SkipApi() : super('https://example.invalid');
  final writes = <Map<String, dynamic>>[];
  ApiException? failure;
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path.endsWith('/skip/')) {
      writes.add(Map.of(json!));
      if (failure != null) throw failure!;
      return {'status': 'skipped', 'recorded_at': skipNow.toIso8601String()};
    }
    if (path == 'dashboard/') {
      return {
        'children': [
          {'id': 1, 'name': 'Test'},
        ],
      };
    }
    throw const ApiException(503);
  }
}

class RestoredSkipStore extends ApiCareStore {
  RestoredSkipStore(super.api, {required super.storage});
  @override
  Future<void> reload() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'skip acknowledgment, uncertain replay across restart and action conflict',
    () async {
      final cancelled = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(ReminderService.channel, (call) async {
            if (call.method == 'removeDose') cancelled.add(call);
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(ReminderService.channel, null),
      );
      final api = SkipApi();
      addTearDown(api.close);
      final storage = CountdownMemoryStorage();
      final care = ApiCareStore(api, storage: storage)..childId = '1';
      addTearDown(care.dispose);
      final dose = skipFixture();
      api.failure = const ApiException(0, uncertain: true);
      await expectLater(care.skipDose(dose), throwsA(isA<ApiException>()));
      expect(dose.skippedAt, isNull);
      expect(cancelled, isEmpty);
      await expectLater(care.confirmDose(dose), throwsA(isA<ApiException>()));
      final restored = RestoredSkipStore(api, storage: storage);
      addTearDown(restored.dispose);
      await restored.initialize();
      api.failure = null;
      await restored.skipDose(dose);
      expect(api.writes[0], api.writes[1]);
      expect(cancelled.single.method, 'removeDose');
      expect(
        (cancelled.single.arguments as Map)['prefix'],
        endsWith('|doses|${dose.id}|'),
      );
      expect(dose.skippedAt!.toUtc(), skipNow);
      expect(dose.takenAt, isNull);
      expect(doseNeedsAttention(dose, '1', skipNow), false);
      await expectLater(restored.skipDose(dose), throwsA(isA<ApiException>()));
    },
  );
  test(
    'definite failure allows new request; unauthorized dose cannot be skipped',
    () async {
      final api = SkipApi();
      addTearDown(api.close);
      final care = ApiCareStore(api, storage: CountdownMemoryStorage())
        ..childId = '1';
      addTearDown(care.dispose);
      await expectLater(
        care.skipDose(skipFixture(allowed: false)),
        throwsA(isA<ApiException>()),
      );
      expect(api.writes, isEmpty);
      api.failure = const ApiException(409);
      final dose = skipFixture();
      await expectLater(care.skipDose(dose), throwsA(isA<ApiException>()));
      expect(dose.resolved, false);
      api.failure = null;
      await care.skipDose(dose);
      expect(api.writes[0]['request_key'], isNot(api.writes[1]['request_key']));
    },
  );
  test('skipped doses never generate medication alarms', () {
    expect(
      reminderPlan(
        {
          'server_now': skipNow.toIso8601String(),
          'events': [],
          'doses': [
            {
              'status': 'skipped',
              'taken_at': null,
              'at': skipNow.add(const Duration(hours: 1)).toIso8601String(),
            },
          ],
        },
        scope: 's',
        deviceNow: skipNow,
      ),
      isEmpty,
    );
  });
  testWidgets(
    'skip requires confirmation, cancellation preserves pending, history says not given',
    (tester) async {
      final care = TestCareStore(seedDoses: false, clock: () => skipNow)
        ..childId = '1';
      final dose = skipFixture();
      care.doses.add(dose);
      addTearDown(care.dispose);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListenableBuilder(
              listenable: care,
              builder: (context, _) => DoseCard(dose: dose, store: care),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Pular'));
      await tester.pump();
      expect(dose.resolved, false);
      await tester.tap(find.text('Cancelar'));
      await tester.pump();
      expect(dose.resolved, false);
      await tester.tap(find.text('Pular'));
      await tester.pump();
      await tester.tap(find.text('Confirmar que não foi dada'));
      await tester.pump();
      expect(dose.skippedAt!.toUtc(), skipNow);
      expect(dose.takenAt, isNull);
      expect(care.entries, isEmpty);
      expect(find.text('Não dada'), findsWidgets);
      expect(find.text('Pular'), findsNothing);
    },
  );
  testWidgets('older API without capability does not offer skip', (
    tester,
  ) async {
    final care = TestCareStore();
    addTearDown(care.dispose);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: DoseCard(dose: skipFixture(allowed: false), store: care),
        ),
      ),
    );
    expect(find.text('Skip'), findsNothing);
  });
}
