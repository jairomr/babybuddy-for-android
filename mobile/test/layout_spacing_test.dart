import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/theme.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'package:babybuddy_mobile/features/more/diaper_inventory_screen.dart';
import 'package:babybuddy_mobile/features/more/pdf_reports_screen.dart';
import 'more_navigation_test.dart' show MoreNavigationApi;

class SpacingApi extends MoreNavigationApi {
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path.contains('/diaper-inventory/')) {
      return {
        'sizes': [
          {'id': 'size_03', 'label': 'P', 'balance': 47},
        ],
        'history': <Map<String, dynamic>>[],
        'available': 47,
        'current_size': 'size_03',
        'alert_days': 3,
        'can_adjust': true,
        'can_configure': true,
      };
    }
    final result = await super.request(path, json: json, form: form);
    if (path.startsWith('pdf-reports/')) {
      result['reports'] = [
        for (var id = 1; id <= 2; id++)
          {'id': id, 'days': 7, 'end_date': '2026-12-04', 'status': 'ready'},
      ];
    }
    return result;
  }
}

void main() {
  for (final width in [360.0, 640.0]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets('stock and PDF spacing at width $width scale $scale', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 1400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final api = SpacingApi();
        addTearDown(api.close);
        Widget app(Widget screen) => MaterialApp(
          locale: const Locale('pt', 'BR'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: careTheme(Brightness.dark),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: screen,
        );
        await tester.pumpWidget(
          app(DiaperInventoryScreen(api: api, childId: '7')),
        );
        await tester.pumpAndSettle();
        final adjust = find.byWidgetPredicate(
          (widget) => widget is FilledButton,
        );
        final settings = find.widgetWithText(
          OutlinedButton,
          'Tamanho e alertas do estoque',
        );
        expect(
          tester.getRect(settings).top - tester.getRect(adjust).bottom,
          closeTo(12, 0.01),
        );
        await tester.tap(adjust);
        await tester.pumpAndSettle();
        final controls = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(DropdownButtonFormField<String>),
        );
        expect(
          tester.getRect(controls.at(1)).top -
              tester.getRect(controls.at(0)).bottom,
          closeTo(12, 0.01),
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(app(PdfReportsScreen(api: api, childId: '7')));
        await tester.pumpAndSettle();
        final tiles = find.descendant(
          of: find.byType(Card),
          matching: find.byType(ListTile),
        );
        expect(tiles, findsNWidgets(2));
        expect(
          tester.getRect(tiles.at(1)).top - tester.getRect(tiles.at(0)).bottom,
          closeTo(12, 0.01),
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}
