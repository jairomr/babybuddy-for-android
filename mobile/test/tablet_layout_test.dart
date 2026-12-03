import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/app.dart';
import 'package:babybuddy_mobile/core/adaptive_layout.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'package:babybuddy_mobile/features/custom_activities/activity_screen.dart';
import 'package:babybuddy_mobile/features/events/events_screen.dart';
import 'support/navigation_fakes.dart';
import 'support/reminder_channel.dart';
import 'widget_test.dart' show launch;

class TabletApi extends NavigationApi {
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path == 'workspace/resources/timers/' && form != null) return {'id': 1};
    if (path == 'workspace/timers/1/status/') {
      return {'start_at': navigationNow.toIso8601String()};
    }
    if (path.startsWith('workspace/resources/timers/?')) {
      return {'rows': [], 'count': 0, 'page_size': 20};
    }
    if (path.startsWith('upcoming/')) {
      return {
        'server_now': navigationNow.toIso8601String(),
        'doses': [],
        'events': [],
      };
    }
    return super.request(path, json: json, form: form);
  }
}

Future<NavigationCare> launchSummary(
  WidgetTester tester, {
  required Size size,
  double scale = 1,
}) async {
  final api = TabletApi();
  addTearDown(api.close);
  final care = NavigationCare(api);
  await care.initialize();
  await care.storage.write('reminder-permission-offered-v1', {'offered': true});
  await launch(tester, size: size, scale: scale, store: care);
  return care;
}

void main() {
  mockReminderChannel();
  testWidgets(
    'tablet care columns retain timer and diaper draft across window resize',
    (tester) async {
      final care = await launchSummary(tester, size: const Size(1280, 800));
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      await care.start(CareKind.feeding);
      care.setDiaper(wet: true, solid: true);
      await tester.pumpAndSettle();
      final started = care.startedAt(CareKind.feeding);
      await tester.tap(find.text('Resumo').last);
      await tester.pumpAndSettle();
      final feeding = tester.getTopLeft(
        find.byKey(const Key('summary-feedings')),
      );
      final diaper = tester.getTopLeft(
        find.byKey(const Key('summary-changes')),
      );
      expect(feeding.dy, diaper.dy);
      expect(diaper.dx, greaterThan(feeding.dx));
      tester.view.physicalSize = const Size(800, 1280);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        4,
      );
      tester.view.physicalSize = const Size(480, 800);
      await tester.pumpAndSettle();
      final compactFeeding = tester.getTopLeft(
        find.byKey(const Key('summary-feedings')),
      );
      final compactDiaper = tester.getTopLeft(
        find.byKey(const Key('summary-changes')),
      );
      expect(compactFeeding.dx, compactDiaper.dx);
      expect(compactDiaper.dy, greaterThan(compactFeeding.dy));
      expect(care.startedAt(CareKind.feeding), started);
      expect(care.draft(CareKind.diaper).wet, true);
      expect(care.draft(CareKind.diaper).solid, true);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('tablet medication confirmation remains two taps', (
    tester,
  ) async {
    final care = await launch(tester, size: const Size(1280, 800));
    await tester.tap(find.text('Remédios').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dei agora').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar administração'));
    await tester.pumpAndSettle();
    expect(care.entries.single.kind, CareKind.medication);
    expect(find.textContaining('Dada às'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'tablet large text and low split window keep navigation reachable',
    (tester) async {
      await launchSummary(tester, size: const Size(1024, 600), scale: 1.6);
      await tester.tap(find.text('Resumo').last);
      await tester.pumpAndSettle();
      final first = tester.getTopLeft(
        find.byKey(const Key('summary-feedings')),
      );
      final second = tester.getTopLeft(
        find.byKey(const Key('summary-changes')),
      );
      expect(first.dx, second.dx);
      expect(second.dy, greaterThan(first.dy));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'tablet custom activity state survives rotation and event form stays bounded',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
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
      await tester.tap(find.text('Atividades').last);
      await tester.pumpAndSettle();
      final state = tester.state(find.byType(ActivityScreen));
      await tester.tap(find.byKey(const ValueKey('activity-shortcut-1')));
      await tester.pumpAndSettle();
      tester.view.physicalSize = const Size(800, 1280);
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(ActivityScreen)), same(state));
      expect(find.text('Concluir'), findsWidgets);
      expect(api.starts, hasLength(1));
      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('open-calendar')));
      await tester.pumpAndSettle();
      expect(find.byType(EventsScreen), findsOneWidget);
      expect(
        tester.getSize(find.byType(ReadingWidth).last).width,
        lessThanOrEqualTo(1280),
      );
      await tester.tap(find.text('Novo evento'));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(EventEditor)).width,
        lessThanOrEqualTo(640),
      );
      await tester.enterText(
        find.byKey(const Key('event-title')),
        'Tablet event',
      );
      tester.view.physicalSize = const Size(800, 1280);
      await tester.pumpAndSettle();
      expect(find.text('Tablet event'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
