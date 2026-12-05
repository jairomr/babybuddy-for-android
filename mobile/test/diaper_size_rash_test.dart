import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/care/diaper_rash_choices.dart';
import 'package:babybuddy_mobile/features/more/diaper_size_forecast.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';

Widget app(
  Widget child, {
  double scale = 1,
  ThemeMode theme = ThemeMode.light,
}) => MaterialApp(
  locale: const Locale('pt', 'BR'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: ThemeData.light(),
  darkTheme: ThemeData.dark(),
  themeMode: theme,
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: SingleChildScrollView(child: child),
    ),
  ),
);

void main() {
  testWidgets('rash is optional, direct, exclusive and deselectable', (
    tester,
  ) async {
    var value = '';
    await tester.pumpWidget(
      app(
        StatefulBuilder(
          builder: (context, setState) => DiaperRashChoices(
            value: value,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
    );
    expect(
      tester
          .widgetList<ChoiceChip>(find.byType(ChoiceChip))
          .any((c) => c.selected),
      false,
    );
    await tester.tap(find.text('Leve'));
    await tester.pump();
    expect(value, 'mild');
    await tester.tap(find.text('Moderada'));
    await tester.pump();
    expect(value, 'moderate');
    expect(
      tester
          .widgetList<ChoiceChip>(find.byType(ChoiceChip))
          .where((c) => c.selected),
      hasLength(1),
    );
    await tester.tap(find.text('Moderada'));
    await tester.pump();
    expect(value, '');
    await tester.tap(find.text('Intensa'));
    await tester.pump();
    expect(value, 'severe');
    await tester.pumpWidget(app(DiaperRashChoices(value: value)));
    expect(
      tester
          .widgetList<ChoiceChip>(find.byType(ChoiceChip))
          .every((c) => c.onSelected == null),
      true,
    );
  });

  final data = <String, dynamic>{
    'status': 'estimated',
    'next_size': 'size_04',
    'reference': {
      'min_kg': 4.25,
      'max_kg': 7,
      'sources': [
        {'name': 'Pampers Brasil'},
        {'name': 'Huggies Brasil'},
      ],
    },
    'latest_weight_kg': 3.45,
    'latest_on': '2026-12-03',
    'estimated_weight_kg': 3.533333333333333,
    'estimated_on': '2026-12-05',
    'change_on': '2027-02-27',
    'days_until_change': 84,
    'horizon_days': null,
  };
  const sizes = [
    {'id': 'size_03', 'label': 'P'},
    {'id': 'size_04', 'label': 'M'},
  ];
  testWidgets(
    'server dates and separate mean bounds render in both themes at large font',
    (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final theme in ThemeMode.values) {
        await tester.pumpWidget(
          app(
            DiaperSizeForecast(
              data: data,
              sizes: sizes,
              currentSize: 'size_03',
            ),
            scale: 1.5,
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('4,25–7 kg'), findsOneWidget);
        expect(
          find.text('P → M em aproximadamente 84 dias — 27/02/2027'),
          findsOneWidget,
        );
        expect(find.textContaining('limitada a 30 dias'), findsNothing);
        expect(find.textContaining('Peso estimado'), findsNothing);
        expect(find.textContaining('03/12/2026'), findsNothing);
        expect(find.textContaining('05/12/2026'), findsNothing);
        expect(tester.takeException(), isNull);
      }
    },
  );
  testWidgets('a missing minimum stays an open bound', (tester) async {
    await tester.pumpWidget(
      app(
        DiaperSizeForecast(
          data: {
            'status': 'insufficient',
            'reference': {
              'min_kg': null,
              'max_kg': 4,
              'sources': [
                {'name': 'Pampers Brasil'},
              ],
            },
          },
          sizes: const [],
        ),
      ),
    );
    expect(find.textContaining('≤ 4 kg'), findsOneWidget);
    expect(find.textContaining('0–4'), findsNothing);
  });
  testWidgets(
    'unavailable states and missing data do not invent dates or weights',
    (tester) async {
      for (final status in [
        'insufficient',
        'stale',
        'not_increasing',
        'beyond_horizon',
        'permission_denied',
        'invalid_trend',
        'reached',
      ]) {
        await tester.pumpWidget(
          app(DiaperSizeForecast(data: {'status': status}, sizes: const [])),
        );
        expect(find.textContaining('Troca estimada:'), findsNothing);
        expect(find.textContaining('Peso estimado:'), findsNothing);
        expect(tester.takeException(), isNull);
      }
    },
  );
}
