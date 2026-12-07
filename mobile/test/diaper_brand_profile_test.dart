import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/more/child_profile_screen.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';

class BrandProfileApi extends BabyBuddyApi {
  BrandProfileApi() : super('https://example.test');
  Map<String, dynamic>? saved;
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (form != null) {
      saved = jsonDecode(form['values']!) as Map<String, dynamic>;
    }
    return {
      'id': 7,
      'kind': 'children',
      'can_change': true,
      'fields': [
        {
          'name': 'first_name',
          'label': 'First name',
          'type': 'text',
          'value': 'Preview',
          'help': '',
        },
        {
          'name': 'diaper_limit_mode',
          'label': 'Diaper weight limits',
          'type': 'radio',
          'value': 'default',
          'options': [
            {'value': 'default', 'label': 'Default'},
            {'value': 'custom', 'label': 'Custom'},
          ],
        },
        {
          'name': 'diaper_brand',
          'label': 'Brand',
          'type': 'text',
          'value': '',
          'help': '',
        },
        {
          'name': 'diaper_size_01_max_kg',
          'label': 'Maximum RN',
          'type': 'number',
          'value': '4',
          'help': '',
        },
      ],
    };
  }
}

void main() {
  testWidgets(
    'profile shows editable brand limits, decimal keyboard and sends values',
    (tester) async {
      final api = BrandProfileApi();
      addTearDown(api.close);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ChildProfileScreen(api: api, childId: '7'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextFormField, 'Brand'), findsNothing);
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Custom').last);
      await tester.pumpAndSettle();
      final brand = find.widgetWithText(TextFormField, 'Brand');
      final maximum = find.widgetWithText(TextFormField, 'Maximum RN');
      await tester.enterText(brand, 'My package');
      await tester.enterText(maximum, '5.5');
      final input = find.descendant(
        of: maximum,
        matching: find.byType(TextField),
      );
      expect(
        tester.widget<TextField>(input).keyboardType,
        const TextInputType.numberWithOptions(decimal: true),
      );
      await tester.ensureVisible(find.text('Salvar registro'));
      await tester.tap(find.text('Salvar registro'));
      await tester.pumpAndSettle();
      expect(api.saved, containsPair('diaper_limit_mode', 'custom'));
      expect(api.saved, containsPair('diaper_brand', 'My package'));
      expect(api.saved, containsPair('diaper_size_01_max_kg', '5.5'));
    },
  );
}
