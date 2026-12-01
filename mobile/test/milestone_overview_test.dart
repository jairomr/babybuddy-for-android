import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/milestones/milestone_overview.dart';
import 'package:babybuddy_mobile/features/milestones/milestone_store.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'milestone_test.dart' as support;

void main() {
  testWidgets(
    'overview lists current pending only and refreshes after opening',
    (tester) async {
      final api = support.MilestoneApi();
      api.rows = [
        support.row(),
        support.row(code: 'done', achieved: '2026-11-29'),
        support.row(code: 'late', end: '2026-11-29'),
        support.row(code: 'future', start: '2026-12-01'),
      ];
      final store = MilestoneStore(api, '7', clock: () => support.today);
      var opened = 0;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MilestoneOverview(
              store: store,
              open: () async {
                opened++;
                api.rows = [];
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Lifts head'), findsOneWidget);
      await tester.tap(find.text('Ver marcos'));
      await tester.pumpAndSettle();
      expect(opened, 1);
      expect(
        find.text('Nenhum marco pendente dentro do período esperado.'),
        findsOneWidget,
      );
      api.readError = const ApiException(403);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(store.error, isNotNull);
      await tester.pump(const Duration(minutes: 1));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      api.close();
    },
  );
}
