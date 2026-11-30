import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/reminders/countdown_reminder_status.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';

class StatusReminders extends ReminderService {
  StatusReminders(super.api);
  bool enabled = false;
  @override
  Future<Map<String, dynamic>> status() async => {
    'enabled': enabled,
    'allowed': enabled,
    'exact': false,
  };
  @override
  Future<void> setEnabled(bool value) async {
    enabled = value;
  }
}

void main() {
  testWidgets(
    'countdown screen exposes notification activation and exact alarm settings',
    (tester) async {
      final api = BabyBuddyApi('https://example.invalid');
      addTearDown(api.close);
      final service = StatusReminders(api);
      final methods = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(ReminderService.channel, (
            MethodCall call,
          ) async {
            methods.add(call.method);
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
          home: Scaffold(body: CountdownReminderStatus(service: service)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ativar notificações'), findsOneWidget);
      await tester.tap(find.text('Ativar notificações'));
      await tester.pumpAndSettle();
      expect(service.enabled, true);
      expect(find.text('Ativar notificações'), findsNothing);
      await tester.tap(find.text('Permitir alarmes exatos'));
      await tester.pumpAndSettle();
      expect(methods, ['exactSettings']);
    },
  );
}
