import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/reminders/care_gap_settings_screen.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/countdown_fakes.dart';
import 'support/summary_fakes.dart';

class GapApi extends SummaryFakeApi {
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path == 'dashboard/') {
      return {
        'children': [
          {
            'id': 7,
            'name': 'Test Child',
            'feeding_interval_minutes': 90,
            'diaper_daily_target': 7,
          },
        ],
      };
    }
    if (path.startsWith('upcoming/')) {
      return {
        'server_now': summaryNow.toIso8601String(),
        'events': [],
        'doses': [],
      };
    }
    if (path.startsWith('countdowns/')) return {'total': 0, 'items': []};
    return super.request(path, json: json, form: form);
  }
}

void main() {
  testWidgets(
    'disabled Android still refreshes profiles and profile off cancels only care gaps',
    (tester) async {
      final api = GapApi();
      addTearDown(api.close);
      final service = ReminderService(api, storage: CountdownMemoryStorage());
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(ReminderService.channel, (call) async {
            calls.add(call);
            return call.method == 'status' ? {'enabled': false} : null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(ReminderService.channel, null),
      );
      await service.sync();
      expect((await service.gaps.read())['7']['feedingMinutes'], 90);
      expect(calls.where((call) => call.method == 'replace'), isEmpty);
      await service.updateProfiles([
        {'id': 7, 'name': 'Test Child'},
      ]);
      expect((calls.last.arguments as Map)['items'], isEmpty);
      expect(calls.last.method, 'replaceCareGaps');
    },
  );
  testWidgets(
    'profile intervals are read-only and local notification permission remains separate',
    (tester) async {
      final api = GapApi();
      addTearDown(api.close);
      final service = ReminderService(api, storage: CountdownMemoryStorage());
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(ReminderService.channel, (call) async {
            calls.add(call);
            if (call.method == 'status') {
              return {'enabled': false, 'allowed': false};
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(ReminderService.channel, null),
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CareGapSettingsScreen(
            service: service,
            childId: '7',
            childName: 'Test Child',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('A cada 90 min'), findsOneWidget);
      expect(find.text('Meta diária: 7 trocas de fralda'), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);
      expect(find.byType(SwitchListTile), findsNothing);
      expect(calls.where((call) => call.method == 'enable'), isEmpty);
      expect((await service.gaps.read())['7']['diaperMinutes'], 1440 / 7);
    },
  );
}
