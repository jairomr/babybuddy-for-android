import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/reminders/notification_inbox.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';

Map<String, dynamic> notificationFixture() => {
  'key': 's|u|1',
  'title': 'Hora do remédio',
  'body': 'Criança de teste',
  'at': DateTime(2026, 12, 1, 10).millisecondsSinceEpoch,
  'read': false,
};
Widget inboxApp(Widget home) => MaterialApp(
  locale: const Locale('pt'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderService.channel, null),
  );
  testWidgets(
    'bell lists latest and marking read updates counter without care writes',
    (tester) async {
      var read = false;
      final methods = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(ReminderService.channel, (call) async {
            methods.add(call.method);
            expect((call.arguments as Map)['scope'], 's|u');
            if (call.method == 'notificationHistory') {
              return [
                {...notificationFixture(), 'read': read},
              ];
            }
            if (call.method == 'markNotificationRead') read = true;
            return null;
          });
      await tester.pumpWidget(
        inboxApp(
          Scaffold(
            appBar: AppBar(actions: const [NotificationBell(scope: 's|u')]),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('Notificações: 1 não lidas'), findsOneWidget);
      await tester.tap(find.byKey(const Key('notification-bell')));
      await tester.pumpAndSettle();
      expect(find.text('Hora do remédio'), findsOneWidget);
      await tester.tap(find.text('Marcar como lida'));
      await tester.pumpAndSettle();
      expect(find.text('Lida'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Notificações'), findsOneWidget);
      expect(methods.toSet(), {'notificationHistory', 'markNotificationRead'});
      await tester.pumpWidget(const SizedBox());
    },
  );
  test(
    'failed marking retains unread and stale refresh cannot undo acknowledgement',
    () async {
      final store = NotificationInboxStore('s|u');
      addTearDown(store.dispose);
      Completer<List<dynamic>>? pending;
      bool fail = true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(ReminderService.channel, (call) async {
            if (call.method == 'notificationHistory') {
              return pending == null ? [notificationFixture()] : pending.future;
            }
            if (fail) throw PlatformException(code: 'failed');
            return null;
          });
      await store.load();
      await store.markRead('s|u|1');
      expect(store.unread, 1);
      expect(store.failed, true);
      fail = false;
      pending = Completer<List<dynamic>>();
      final refresh = store.load();
      await Future<void>.delayed(Duration.zero);
      await store.markRead('s|u|1');
      pending.complete([notificationFixture()]);
      await refresh;
      expect(store.unread, 0);
    },
  );
}
