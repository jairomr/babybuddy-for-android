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
