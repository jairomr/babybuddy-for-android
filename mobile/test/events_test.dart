import 'support/reminder_channel.dart';
import 'support/countdown_fakes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/events/events_store.dart';
import 'package:babybuddy_mobile/features/events/events_screen.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/events_fakes.dart';

Widget app(Widget home) => MaterialApp(
  locale: const Locale('pt'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);
void main() {
  mockReminderChannel();
  test(
    'multi-day entries deduplicate and load failure keeps previous month data',
    () async {
      final api = EventsFakeApi();
      addTearDown(api.close);
      final store = EventsStore(api, '1');
      await store.load(DateTime(2026, 11));
      expect(store.entries, hasLength(1));
      expect(store.canAdd, isTrue);
      api.fail = true;
      await expectLater(store.load(DateTime(2026, 12)), throwsException);
      expect(store.entries.single.title, 'Consulta pediátrica');
    },
  );
  testWidgets('agenda creates event with selected child and UTC timestamp', (
    tester,
  ) async {
    final api = EventsFakeApi()..calendarEventAt = DateTime.now();
    addTearDown(api.close);
    final store = EventsStore(api, '1');
    await tester.pumpWidget(
      app(
        EventsScreen(
          store: store,
          reminders: ReminderService(api, storage: CountdownMemoryStorage()),
          childName: 'Test Child',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Consulta pediátrica'), findsOneWidget);
    await tester.tap(find.text('Novo evento'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('event-title')), 'Vacina');
    await tester.ensureVisible(find.text('Salvar evento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar evento'));
    await tester.pumpAndSettle();
    expect(api.writes, hasLength(1));
    expect(api.writes.single['title'], 'Vacina');
    expect(api.writes.single['child'], '1');
    expect(api.writes.single['start'], endsWith('Z'));
    expect(find.byType(EventEditor), findsNothing);
  });
  testWidgets('uncertain save keeps draft and prevents duplicate submission', (
    tester,
  ) async {
    final api = EventsFakeApi()..loseWrite = true;
    addTearDown(api.close);
    final store = EventsStore(api, '1')..canAdd = true;
    await tester.pumpWidget(
      app(
        Scaffold(
          body: EventEditor(store: store, data: await store.form()),
        ),
      ),
    );
    await tester.enterText(find.byKey(const Key('event-title')), 'Consulta');
    await tester.ensureVisible(find.text('Salvar evento'));
    await tester.tap(find.text('Salvar evento'));
    await tester.pumpAndSettle();
    expect(api.writes, hasLength(1));
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(find.textContaining('pode ter salvo'), findsOneWidget);
    expect(find.text('Consulta'), findsOneWidget);
  });
}
