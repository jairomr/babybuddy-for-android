import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/countdowns/countdown_store.dart';
import 'package:babybuddy_mobile/features/countdowns/countdown_screen.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/countdown_fakes.dart';

void main() {
  testWidgets(
    'slow background refresh keeps countdown and start button mounted',
    (tester) async {
      final api = CountdownFakeApi()..item = activityFixture();
      addTearDown(api.close);
      var now = countdownNow;
      final store = CountdownStore(
        api,
        childId: '7',
        childName: 'Test',
        storage: CountdownMemoryStorage(),
        clock: () => now,
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CountdownScreen(store: store),
        ),
      );
      await tester.pumpAndSettle();
      final delayed = Completer<Map<String, dynamic>>();
      api.delayedRead = delayed;
      now = now.add(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 5));
      expect(store.syncing, true);
      expect(find.text('00:19:55'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('start-countdown-1')))
            .onPressed,
        isNotNull,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is LinearProgressIndicator && w.value == null,
        ),
        findsNothing,
      );
      await tester.pumpWidget(const SizedBox());
      delayed.complete({});
      await tester.pump();
    },
  );
  testWidgets(
    'saved burping countdown starts in one tap and can be cancelled',
    (tester) async {
      final api = CountdownFakeApi();
      addTearDown(api.close);
      final store = CountdownStore(
        api,
        childId: '7',
        childName: 'Test Child',
        storage: CountdownMemoryStorage(),
        clock: () => countdownNow,
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CountdownScreen(store: store, initialTab: 1),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Arroto'), findsOneWidget);
      await tester.tap(find.byKey(const Key('start-countdown-1')));
      await tester.pumpAndSettle();
      expect(find.text('00:20:00'), findsOneWidget);
      expect(api.starts, hasLength(1));
      await tester.ensureVisible(find.text('Cancelar contagem'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar contagem'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Diário'));
      await tester.pumpAndSettle();
      expect(find.text('Cancelada'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
