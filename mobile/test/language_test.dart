import 'dart:convert';
import 'dart:io';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'package:babybuddy_mobile/l10n/language_select.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';
import 'support/reminder_channel.dart';
import 'widget_test.dart' show launch;

void main() {
  mockReminderChannel();
  test(
    'all platform languages have complete catalogs and intact placeholders',
    () {
      final source =
          jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync()) as Map;
      final keys = source.keys
          .where((key) => !(key as String).startsWith('@'))
          .toSet();
      final pattern = RegExp(r'\{\w+\}');
      expect(platformLanguages.length, 28);
      for (final locale in platformLanguages.keys) {
        expect(AppLocalizations.supportedLocales, contains(locale));
        final data =
            jsonDecode(
                  File(
                    'lib/l10n/app_${locale.toString()}.arb',
                  ).readAsStringSync(),
                )
                as Map;
        expect(
          data.keys.where((key) => !(key as String).startsWith('@')).toSet(),
          keys,
          reason: '$locale',
        );
        for (final key in keys) {
          expect(data[key], isNotEmpty, reason: '$locale/$key');
          expect(
            pattern
                .allMatches(data[key] as String)
                .map((match) => match[0])
                .toList()
              ..sort(),
            pattern
                .allMatches(source[key] as String)
                .map((match) => match[0])
                .toList()
              ..sort(),
            reason: '$locale/$key',
          );
        }
      }
    },
  );

  test('regional tags retain the platform meaning', () {
    expect(platformLanguageTag(const Locale('pt')), 'pt-BR');
    expect(platformLanguageTag(const Locale('pt', 'PT')), 'pt');
    expect(platformLanguageTag(const Locale('zh', 'TW')), 'zh-tw');
    expect(platformLocale(const Locale('zh', 'CN')).scriptCode, 'Hans');
    expect(platformLocale(const Locale('xx')), const Locale('en', 'US'));
  });

  testWidgets('language select changes the app without losing the care draft', (
    tester,
  ) async {
    final store = await launch(tester);
    store.draft(CareKind.feeding).notes = 'Keep this draft';
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    final select = find.byType(DropdownButtonFormField<Locale>);
    expect(select, findsOneWidget);
    final dropdown = tester.widget<DropdownButton<Locale>>(
      find.byType(DropdownButton<Locale>),
    );
    expect(dropdown.items, hasLength(28));
    await tester.tap(select);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Español'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Español').last);
    await tester.pumpAndSettle();
    expect(
      Localizations.localeOf(tester.element(find.byType(Scaffold).first)),
      const Locale('es'),
    );
    expect(store.draft(CareKind.feeding).notes, 'Keep this draft');
    await tester.pumpWidget(const SizedBox());
  });

  for (final locale in platformLanguages.keys) {
    testWidgets('compact select and Material translations load for $locale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: LanguageSelect(onChanged: (_) {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final element = tester.element(find.byType(LanguageSelect));
      expect(
        Directionality.of(element),
        locale.languageCode == 'he' ? TextDirection.rtl : TextDirection.ltr,
      );
      expect(find.text(platformLanguages[locale]!), findsOneWidget);
      expect(MaterialLocalizations.of(element).okButtonLabel, isNotEmpty);
      expect(
        DateFormat.yMMMMd(locale.toLanguageTag()).format(DateTime(2026, 12, 1)),
        isNotEmpty,
      );
      expect(
        NumberFormat.decimalPattern(locale.toLanguageTag()).format(12.5),
        isNotEmpty,
      );
    });
  }
}
