import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/app.dart';
import 'package:babybuddy_mobile/features/more/child_profile_screen.dart';
import 'package:babybuddy_mobile/features/more/diaper_inventory_screen.dart';
import 'package:babybuddy_mobile/features/more/pdf_reports_screen.dart';
import 'support/navigation_fakes.dart';
import 'support/reminder_channel.dart';

class MoreNavigationApi extends NavigationApi {
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path.startsWith('workspace/resources/children/')) {
      return {
        'id': 7,
        'kind': 'children',
        'can_change': true,
        'fields': <Map<String, dynamic>>[],
      };
    }
    if (path.contains('/diaper-inventory/')) {
      return {
        'sizes': <Map<String, dynamic>>[],
        'history': <Map<String, dynamic>>[],
        'available': 0,
        'can_adjust': false,
        'can_configure': false,
      };
    }
    if (path.startsWith('pdf-reports/')) {
      return {
        'enabled': true,
        'today': '2026-12-04',
        'languages': [
          {'code': 'pt-br', 'label': 'Português'},
        ],
        'reports': <Map<String, dynamic>>[],
      };
    }
    return super.request(path, json: json, form: form);
  }
}

void main() {
  mockReminderChannel();
  testWidgets(
    'plus opens all five destinations and keeps existing navigation',
    (tester) async {
      tester.view.physicalSize = const Size(430, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = MoreNavigationApi();
      addTearDown(api.close);
      final care = NavigationCare(api);
      addTearDown(care.dispose);
      await care.initialize();
      await care.storage.write('reminder-permission-offered-v1', {
        'offered': true,
      });
      await tester.pumpWidget(
        BabyBuddyApp(store: care, initialLocale: const Locale('pt', 'BR')),
      );
      await tester.pumpAndSettle();
      for (final entry in <String, Type>{
        'more-child-profile': ChildProfileScreen,
        'more-diaper-stock': DiaperInventoryScreen,
        'more-pdf-reports': PdfReportsScreen,
      }.entries) {
        await tester.tap(find.byKey(const Key('open-more-menu')));
        await tester.pumpAndSettle();
        for (final key in [
          'more-child-profile',
          'more-diaper-stock',
          'more-pdf-reports',
          'more-metrics',
          'more-incidents',
        ]) {
          expect(find.byKey(Key(key)), findsOneWidget);
        }
        await tester.tap(find.byKey(Key(entry.key)));
        await tester.pumpAndSettle();
        expect(find.byType(entry.value), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Resumo').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('care-diaper-stock')), findsOneWidget);
      final sections = find.byKey(const Key('summary-sections'));
      await tester.tap(
        find.descendant(of: sections, matching: find.text('Resumo')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('care-diaper-stock')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
