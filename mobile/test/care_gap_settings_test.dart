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
    'independent blank defaults, validates input and schedules feeding from completion',
    (tester) async {
      final api = GapApi();
      addTearDown(api.close);
      final service = ReminderService(api, storage: CountdownMemoryStorage());
      final calls = <MethodCall>[];
      var enabled = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(ReminderService.channel, (call) async {
            calls.add(call);
            if (call.method == 'enable') {
              enabled = true;
              return true;
            }
            if (call.method == 'status') {
              return {'enabled': enabled, 'allowed': true, 'exact': true};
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
      expect(
        tester
            .widget<SwitchListTile>(find.byKey(const Key('feeding-enabled')))
            .value,
        false,
      );
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('feeding-minutes')))
            .controller!
            .text,
        isEmpty,
      );
      await tester.tap(find.byKey(const Key('feeding-enabled')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byType(FilledButton),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(
        find.text('Informe um intervalo maior que zero, até 365 dias.'),
        findsOneWidget,
      );
      expect(calls.where((c) => c.method == 'replace'), isEmpty);
      await tester.scrollUntilVisible(
        find.byKey(const Key('feeding-minutes')),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(find.byKey(const Key('feeding-hours')), '1');
      await tester.enterText(find.byKey(const Key('feeding-minutes')), '30');
      await tester.scrollUntilVisible(
        find.byType(FilledButton),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      final data = (await service.gaps.read())['7'];
      expect(data['feedingEnabled'], true);
      expect(data['feedingMinutes'], 90);
      expect(data['diaperEnabled'], false);
      expect(
        data['feedingLast'],
        DateTime(2026, 11, 30, 8, 15).toUtc().toIso8601String(),
      );
      final plan =
          (calls.singleWhere((c) => c.method == 'replace').arguments
                  as Map)['items']
              as List;
      expect(plan.single['kind'], 'feeding_gap');
      expect(plan.single['key'], contains('|90'));
      expect(
        find.text('Configuração salva e lembretes sincronizados.'),
        findsOneWidget,
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CareGapSettingsScreen(
            key: const Key('reopen'),
            service: service,
            childId: '7',
            childName: 'Test Child',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('feeding-hours')))
            .controller!
            .text,
        '1',
      );
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('feeding-minutes')))
            .controller!
            .text,
        '30',
      );
    },
  );
}
