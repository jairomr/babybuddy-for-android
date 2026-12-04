import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/app.dart';
import 'package:babybuddy_mobile/features/custom_activities/activity_screen.dart';
import 'package:babybuddy_mobile/features/events/events_screen.dart';
import 'support/navigation_fakes.dart';
import 'support/reminder_channel.dart';

void main() {
  mockReminderChannel();
  testWidgets(
    'profile age, named activity shortcuts, creation and timer survive parent ticks',
    (tester) async {
      final api = NavigationApi();
      addTearDown(api.close);
      final care = NavigationCare(api);
      addTearDown(care.dispose);
      await care.initialize();
      await care.storage.write('reminder-permission-offered-v1', {
        'offered': true,
      });
      await tester.pumpWidget(
        BabyBuddyApp(store: care, initialLocale: const Locale('pt')),
      );
      await tester.pumpAndSettle();
      expect(care.childBirthDate('7'), DateTime(2026, 8, 1));
      expect(find.text('4 meses'), findsOneWidget);
      expect(find.text('Consulta pediátrica'), findsOneWidget);
      expect(
        tester
            .widget<NavigationBar>(find.byType(NavigationBar))
            .destinations
            .map((w) => (w as NavigationDestination).label),
        ['Hoje', 'Remédios', 'Marcos', 'Atividades', 'Resumo'],
      );
      await tester.tap(find.byKey(const Key('activities-tab')));
      await tester.pumpAndSettle();
      expect(find.byType(ActivityScreen), findsOneWidget);
      final first = find.byKey(const ValueKey('activity-shortcut-1'));
      await tester.ensureVisible(first);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      expect(first, findsOneWidget);
      await tester.tap(first);
      await tester.pumpAndSettle();
      expect(api.starts.single['child_id'], 7);
      expect(api.starts.single['revision_id'], 1);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Leitura'), findsOneWidget);
      expect(find.text('Concluir'), findsWidgets);
      await tester.tap(find.text('Catálogo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nova atividade'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Histórias');
      await tester.tap(find.widgetWithText(ChoiceChip, 'Brincadeiras'));
      await tester.pump();
      await tester.tap(find.text('Salvar registro'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('activity-shortcut-3')), findsOneWidget);
      await tester.tap(find.text('Criança de teste').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Outra criança'));
      await tester.pumpAndSettle();
      expect(care.childId, '8');
      expect(find.text('1 dia'), findsOneWidget);
      final otherShortcut = find.byKey(const ValueKey('activity-shortcut-2'));
      await tester.ensureVisible(otherShortcut);
      await tester.tap(otherShortcut);
      await tester.pumpAndSettle();
      expect(api.starts.last['child_id'], 8);
      await tester.tap(find.byKey(const Key('open-calendar')));
      await tester.pumpAndSettle();
      expect(find.byType(EventsScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'summary and journal share the same destination and keep history controls',
    (tester) async {
      final api = NavigationApi();
      addTearDown(api.close);
      final care = NavigationCare(api);
      addTearDown(care.dispose);
      await care.initialize();
      await care.storage.write('reminder-permission-offered-v1', {
        'offered': true,
      });
      await tester.pumpWidget(
        BabyBuddyApp(store: care, initialLocale: const Locale('pt')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Resumo').last);
      await tester.pumpAndSettle();
      expect(find.text('Diário'), findsOneWidget);
      expect(find.byKey(const Key('open-platform')), findsNothing);
      await tester.tap(find.text('Diário'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('open-platform')), findsOneWidget);
      await tester.ensureVisible(find.text('Diário').last);
      await tester.pumpAndSettle();
      expect(find.text('Registro de teste'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
