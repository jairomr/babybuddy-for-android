import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/care/journal_record_editor.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';

class RashEditorApi extends BabyBuddyApi {
  RashEditorApi() : super('https://example.test');
  final writes = <Map>[];
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (form != null) {
      writes.add(jsonDecode(form['values']!) as Map);
      return {'id': 1};
    }
    return {
      'id': 1,
      'kind': 'changes',
      'can_change': true,
      'fields': [
        {
          'name': 'child',
          'value': '7',
          'label': 'Child',
          'disabled': true,
          'type': 'text',
        },
        {
          'name': 'rash_severity',
          'value': 'moderate',
          'label': 'Diaper rash',
          'required': false,
          'type': 'radio',
          'options': [
            {'value': '', 'label': 'Not recorded'},
            {'value': 'mild', 'label': 'Mild'},
            {'value': 'moderate', 'label': 'Moderate'},
            {'value': 'severe', 'label': 'Severe'},
          ],
        },
      ],
    };
  }
}

void main() {
  testWidgets('journal restores severity and sends an explicit clear', (
    tester,
  ) async {
    final api = RashEditorApi();
    addTearDown(api.close);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pt', 'BR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: JournalRecordEditor(
          api: api,
          resource: 'changes',
          child: '7',
          id: 1,
          title: 'Fralda',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const Key('diaper-rash-moderate')))
          .selected,
      true,
    );
    await tester.tap(find.text('Moderada'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('journal-save-edit')));
    await tester.pumpAndSettle();
    expect(api.writes.single['rash_severity'], '');
  });
}
