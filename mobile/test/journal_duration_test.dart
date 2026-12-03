import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/care/journal_countdowns.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/countdown_fakes.dart';

void main() {
  for (final seconds in [59, 60, 61]) {
    testWidgets('cancelled countdown lasting $seconds seconds', (tester) async {
      final api = CountdownFakeApi()
        ..item = {
          ...activityFixture(status: 'cancelled'),
          'ended_at': countdownNow
              .add(Duration(seconds: seconds))
              .toIso8601String(),
        };
      addTearDown(api.close);
      final care = ApiCareStore(api, storage: CountdownMemoryStorage())
        ..childId = '7';
      addTearDown(care.dispose);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: JournalCountdowns(
              care: care,
              entryCard: (_) => const SizedBox(),
              empty: () => const Text('empty'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Arroto'), findsOneWidget);
      expect(find.text('Cancelled'), findsOneWidget);
      expect(
        find.textContaining('Elapsed time'),
        seconds > 60 ? findsOneWidget : findsNothing,
      );
    });
  }
}
