import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/summary/care_insights.dart';
import 'package:babybuddy_mobile/features/health/health_chart.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';

class InsightApi extends BabyBuddyApi {
  InsightApi() : super('http://localhost/');
  bool fail = false;
  final paths = <String>[];
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    paths.add(path);
    if (fail) throw const ApiException(503);
    return {'sections': sections};
  }
}

const sections = [
  {
    'kind': 'weight',
    'title': 'Weight',
    'paragraphs': ['Increase: 1 kg', 'Estimate: 7 kg'],
  },
  {
    'kind': 'feeding',
    'title': 'Breastfeeding',
    'paragraphs': ['Percentile: 50; sample: 15'],
  },
];

Widget app(Widget child, {bool dark = false}) => MaterialApp(
  theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  infographicTests();
  bmiCardTests();
  for (final dark in [false, true]) {
    testWidgets('shared narratives render in summaries and reports $dark', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(const CareInsightSections(sections: sections), dark: dark),
      );
      await tester.pumpAndSettle();
      expect(find.text('Increase: 1 kg'), findsOneWidget);
      expect(find.text('Percentile: 50; sample: 15'), findsOneWidget);
      await tester.pumpWidget(
        app(
          const HealthChart(figure: {'data': [], 'insights': sections}),
          dark: dark,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Estimate: 7 kg'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(app(const CareInsightSections(sections: [])));
      expect(find.byType(Card), findsNothing);
    });
  }
  testWidgets('loads, changes child, refreshes and retries failures', (
    tester,
  ) async {
    final api = InsightApi();
    addTearDown(api.close);
    Widget panel(String child, int refresh) =>
        app(CareInsights(api: api, childId: child, refreshKey: refresh));
    await tester.pumpWidget(panel('1', 1));
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Increase: 1 kg'), findsOneWidget);
    await tester.pumpWidget(panel('2', 1));
    await tester.pumpAndSettle();
    expect(api.paths.last, 'care-insights/?child_id=2');
    api.fail = true;
    await tester.pumpWidget(panel('2', 2));
    await tester.pumpAndSettle();
    expect(find.byType(TextButton), findsOneWidget);
    api.fail = false;
    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();
    expect(find.text('Increase: 1 kg'), findsOneWidget);
    final count = api.paths.length;
    await tester.pumpWidget(panel('2', 2));
    await tester.pumpAndSettle();
    expect(api.paths.length, count);
  });
}

// Covers the structured API addition without changing legacy-server fallback.
void infographicTests() {
  for (final dark in [false, true]) {
    testWidgets('infographics render at narrow width with large text $dark', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final comparison = {
        'title': 'WHO P3–P97',
        'status': 'within',
        'label': 'Within reference',
        'lower': 'P3 · 3 kg',
        'upper': 'P97 · 7 kg',
        'position': 50,
        'description': 'Descriptive, not a diagnosis',
        'source_label': 'WHO',
        'source_url': 'https://www.who.int/tools/child-growth-standards',
      };
      final section = {
        'kind': 'weight',
        'title': 'Weight',
        'paragraphs': ['Detailed explanation'],
        'metrics': [
          {
            'label': 'Latest measurement',
            'value': '5 kg',
            'detail': '04/12/2026',
          },
          {'label': 'Increase', 'value': '1 kg', 'detail': '30 days'},
        ],
        'comparison': comparison,
        'details_label': 'Details',
      };
      await tester.pumpWidget(
        app(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
            child: CareInsightSections(sections: [section]),
          ),
          dark: dark,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('5 kg'), findsOneWidget);
      expect(find.text('P97 · 7 kg'), findsOneWidget);
      expect(find.text('Within reference'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.byType(ExpansionTile));
      await tester.tap(find.text('Details'));
      await tester.pumpAndSettle();
      expect(find.text('Detailed explanation'), findsOneWidget);
      await tester.pumpWidget(
        app(
          CareInsightSections(
            sections: [
              {
                ...section,
                'kind': 'feeding',
                'comparison': {
                  ...comparison,
                  'status': 'history',
                  'position': 100,
                  'source_url': '',
                },
              },
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        app(
          CareInsightSections(
            sections: [
              {
                ...section,
                'kind': 'feeding',
                'metrics': [
                  {
                    'label': 'Median · previous 7 days',
                    'value': '10.5 min',
                    'detail': 'Latest session excluded',
                  },
                  {
                    'label': 'Central 50% of durations',
                    'value': '9.2–11.8 min',
                    'detail': '6 previous sessions',
                  },
                ],
                'comparison': {
                  ...comparison,
                  'status': 'history-band',
                  'position': 35,
                  'description':
                      '6 sessions used; 2 outlier durations excluded',
                  'source_label': 'Statistical method (NIST)',
                  'source_url':
                      'https://www.itl.nist.gov/div898/handbook/eda/section3/boxplot.htm',
                },
              },
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('10.5 min'), findsOneWidget);
      expect(
        find.text('6 sessions used; 2 outlier durations excluded'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        app(
          CareInsightSections(
            sections: [
              {
                ...section,
                'kind': 'height',
                'metrics': [],
                'comparison': {...comparison, 'position': null},
              },
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('P97 · 7 kg'), findsNothing);
      expect(find.text('Detailed explanation'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

void bmiCardTests() {
  for (final dark in [false, true]) {
    testWidgets(
      'BMI card preserves source measurements on a narrow screen $dark',
      (tester) async {
        tester.view.physicalSize = const Size(320, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          app(
            const CareInsightSections(
              sections: [
                ...sections,
                {
                  'kind': 'height',
                  'title': 'Height',
                  'paragraphs': ['Height history'],
                },
                {
                  'kind': 'bmi',
                  'title': 'Estimated BMI',
                  'metrics': [
                    {
                      'label': 'Estimated BMI',
                      'value': '16.00 kg/m²',
                      'detail': '25/11/2026',
                    },
                    {
                      'label': 'Weight used',
                      'value': '4 kg',
                      'detail': '20/11/2026',
                    },
                    {
                      'label': 'Length/height used',
                      'value': '50 cm',
                      'detail': '25/11/2026',
                    },
                  ],
                  'paragraphs': [
                    'BMI = kg / m²',
                    'Pairing is not a WHO recommendation',
                  ],
                  'details_label': 'How to read these numbers',
                },
              ],
            ),
            dark: dark,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('16.00 kg/m²'), findsOneWidget);
        expect(find.text('Weight used'), findsOneWidget);
        expect(find.byIcon(Icons.insights_outlined), findsOneWidget);
        expect(find.byType(Card), findsNWidgets(4));
        expect(tester.takeException(), isNull);
      },
    );
  }
}
