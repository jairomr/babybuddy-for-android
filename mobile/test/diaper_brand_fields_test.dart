import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/more/diaper_brand_fields.dart';
import 'package:babybuddy_mobile/features/more/diaper_size_forecast.dart';
import 'diaper_size_rash_test.dart' show app;

void main() {
  test('recognizes only brand fields', () {
    for (final name in [
      'diaper_brand',
      'diaper_limit_mode',
      'diaper_size_01_min_kg',
      'diaper_size_07_max_kg',
    ]) {
      expect(isDiaperBrandField(name), true);
    }
    for (final name in [
      'first_name',
      'diaper_interval_mode',
      'diaper_size_08_max_kg',
    ]) {
      expect(isDiaperBrandField(name), false);
    }
  });
  testWidgets('uses current mode, filters unrelated and disabled fields', (
    tester,
  ) async {
    final fields = [
      {'name': 'diaper_limit_mode', 'value': 'default'},
      {'name': 'diaper_brand', 'value': 'Brand'},
      {'name': 'diaper_size_01_max_kg', 'value': '4.5'},
      {'name': 'diaper_size_01_min_kg', 'disabled': true},
      {'name': 'first_name'},
    ];
    Widget render(Map f) => Text('${f['name']}');
    await tester.pumpWidget(
      app(DiaperBrandFields(fields: fields, changes: const {}, render: render)),
    );
    expect(find.text('diaper_limit_mode'), findsOneWidget);
    expect(find.text('diaper_brand'), findsNothing);
    await tester.pumpWidget(
      app(
        DiaperBrandFields(
          fields: fields,
          changes: const {'diaper_limit_mode': 'custom'},
          render: render,
        ),
      ),
    );
    expect(find.text('diaper_brand'), findsOneWidget);
    expect(find.text('diaper_size_01_max_kg'), findsOneWidget);
    expect(find.text('diaper_size_01_min_kg'), findsNothing);
    expect(find.text('first_name'), findsNothing);
    await tester.pumpWidget(
      app(
        DiaperBrandFields(fields: const [], changes: const {}, render: render),
      ),
    );
    expect(find.text('diaper_limit_mode'), findsNothing);
  });
  testWidgets(
    'custom ranges display brand and open bounds without average sources',
    (tester) async {
      for (final bounds in [
        [3.5, 8],
        [3.5, null],
        [null, null],
      ]) {
        await tester.pumpWidget(
          app(
            DiaperSizeForecast(
              data: {
                'status': 'no_upper_bound',
                'reference': {
                  'kind': 'custom',
                  'brand': 'My brand',
                  'min_kg': bounds[0],
                  'max_kg': bounds[1],
                },
              },
              sizes: const [],
            ),
          ),
        );
        expect(find.text('My brand'), findsOneWidget);
        expect(
          find.textContaining('Faixa de peso configurada'),
          findsOneWidget,
        );
        expect(find.textContaining('Não há limite máximo'), findsOneWidget);
        expect(find.textContaining('Fonte'), findsNothing);
        expect(tester.takeException(), isNull);
      }
    },
  );
}
