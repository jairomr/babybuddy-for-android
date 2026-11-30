import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_prompt.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/countdown_fakes.dart';

class PromptReminders extends ReminderService {
  PromptReminders(super.api);
  int requests = 0;
  bool allowed = true;
  bool enabled = false;
  @override
  Future<Map<String, dynamic>> status() async => {
    'enabled': enabled,
    'allowed': allowed,
  };
  @override
  Future<void> setEnabled(bool value) async {
    requests++;
    enabled = allowed;
  }
}

void main() {
  for (final accept in [false, true]) {
    testWidgets('notification offer persists choice: accept=$accept', (
      tester,
    ) async {
      final api = BabyBuddyApi('https://example.invalid');
      addTearDown(api.close);
      final service = PromptReminders(api);
      final storage = CountdownMemoryStorage();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => offerReminders(context, service, storage),
                child: const Text('offer'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('offer'));
      await tester.pumpAndSettle();
      expect(find.text('Ativar lembretes de cuidados?'), findsOneWidget);
      await tester.tap(find.text(accept ? 'Ativar notificações' : 'Agora não'));
      await tester.pumpAndSettle();
      expect(service.requests, accept ? 1 : 0);
      await tester.tap(find.text('offer'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(service.requests, accept ? 1 : 0);
    });
  }
}
