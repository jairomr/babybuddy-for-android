import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/alerts/today_alerts_panel.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'today_alerts_preview_test.dart';

void main() {
  testWidgets(
    'expired feeding and milestones use cards; mark today clears only milestone',
    (tester) async {
      final api = AlertPreviewApi();
      addTearDown(api.close);
      final care = AlertPreviewCare(api);
      addTearDown(care.dispose);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(child: TodayAlertsPanel(care: care)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('alert-feeding')), findsOneWidget);
      expect(find.byKey(const ValueKey('alert-diaper')), findsNothing);
      expect(
        find.byKey(const ValueKey('alert-milestone-current')),
        findsOneWidget,
      );
      expect(find.text('Visto antes'), findsOneWidget);
      final buttons = find.descendant(
        of: find.byKey(const ValueKey('alert-milestone-current')),
        matching: find.byWidgetPredicate((widget) => widget is FilledButton),
      );
      await tester.ensureVisible(buttons);
      await tester.tap(buttons);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('alert-milestone-current')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('alert-feeding')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
