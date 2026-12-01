import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/app.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'package:babybuddy_mobile/features/milestones/milestone_screen.dart';
import 'package:babybuddy_mobile/features/session/session_storage.dart';
import 'milestone_test.dart' as support;

class NavigationStorage extends SessionStorage {
  @override
  Future<Map<String, dynamic>?> read(String key) async => {'offered': true};
}

class NavigationCare extends ApiCareStore {
  NavigationCare(super.api) : super(storage: NavigationStorage()) {
    childId = '7';
  }
  @override
  Map<String, String> get childNames => {'7': 'Test child'};
  @override
  DateTime get serverNow => support.today;
}

void main() {
  testWidgets('opens milestones for the selected child from care', (
    tester,
  ) async {
    final api = support.MilestoneApi();
    final care = NavigationCare(api);
    await tester.pumpWidget(
      BabyBuddyApp(store: care, initialLocale: const Locale('pt')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('milestones-tab')));
    await tester.pumpAndSettle();
    expect(find.byType(MilestoneScreen), findsOneWidget);
    expect(api.path, contains('child_id=7'));
    expect(find.text('Lifts head'), findsOneWidget);
    final navigation = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(navigation.selectedIndex, 2);
    expect(
      navigation.destinations
          .cast<NavigationDestination>()
          .map((d) => d.label)
          .toList(),
      ['Hoje', 'Remédios', 'Marcos', 'Atividades', 'Resumo'],
    );
    await tester.tap(find.widgetWithText(NavigationDestination, 'Resumo'));
    await tester.pumpAndSettle();
    expect(find.byType(MilestoneScreen), findsNothing);
    await tester.tap(find.byKey(const Key('milestones-tab')));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    care.dispose();
    api.close();
  });
}
