import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/more/diaper_stock_card.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';

class InventoryCardApi extends BabyBuddyApi {
  InventoryCardApi() : super('https://example.test');
  final paths = <String>[];
  Object? error;
  Completer<Map<String, dynamic>>? pending;
  Map<String, dynamic> data = {
    'current_size': 'size_03',
    'available': 47,
    'daily_average': 8,
    'days_remaining': 5.875,
    'estimated_end': '2026-12-10T12:00:00Z',
    'sufficient_data': true,
    'provisional': true,
    'sizes': [
      {'id': 'size_03', 'label': 'P', 'balance': 47},
    ],
    'history': [],
    'can_adjust': false,
    'can_configure': false,
  };
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    expect(json, isNull);
    expect(form, isNull);
    paths.add(path);
    if (error != null) throw error!;
    return pending?.future ?? data;
  }
}

void main() {
  Widget app(InventoryCardApi api, {String child = '1', int refresh = 0}) =>
      MaterialApp(
        locale: const Locale('pt', 'BR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: DiaperStockCard(api: api, childId: child, refreshKey: refresh),
        ),
      );
  testWidgets(
    'shows server forecast, retains data during refresh and opens stock',
    (tester) async {
      final api = InventoryCardApi();
      addTearDown(api.close);
      await tester.pumpWidget(app(api));
      await tester.pumpAndSettle();
      expect(find.textContaining('47'), findsOneWidget);
      expect(find.textContaining('5,9'), findsOneWidget);
      api.pending = Completer();
      await tester.pumpWidget(app(api, refresh: 1));
      await tester.pump();
      expect(find.textContaining('47'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      api.pending!.complete({...api.data, 'available': 46});
      await tester.pumpAndSettle();
      expect(find.textContaining('46'), findsOneWidget);
      api.pending = null;
      await tester.tap(find.byKey(const Key('open-care-diaper-stock')));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(api.paths.length, 4);
    },
  );
  testWidgets(
    'child switch discards old values and ignores its pending response',
    (tester) async {
      final api = InventoryCardApi()..pending = Completer();
      addTearDown(api.close);
      final old = api.pending!;
      await tester.pumpWidget(app(api));
      await tester.pump();
      api.pending = null;
      api.data = {...api.data, 'available': 10, 'provisional': false};
      await tester.pumpWidget(app(api, child: '2'));
      await tester.pumpAndSettle();
      old.complete({...api.data, 'available': 47});
      await tester.pumpAndSettle();
      expect(find.text('10'), findsOneWidget);
      expect(find.text('47'), findsNothing);
      expect(api.paths.last, 'children/2/diaper-inventory/');
    },
  );
  testWidgets('unconfigured and insufficient states do not invent a forecast', (
    tester,
  ) async {
    final api = InventoryCardApi();
    addTearDown(api.close);
    api.data = {...api.data, 'current_size': null};
    await tester.pumpWidget(app(api));
    await tester.pumpAndSettle();
    expect(find.textContaining('5,9'), findsNothing);
    api.data = {
      ...api.data,
      'current_size': 'size_03',
      'sufficient_data': false,
      'daily_average': null,
      'provisional': false,
    };
    await tester.pumpWidget(app(api, refresh: 1));
    await tester.pumpAndSettle();
    expect(find.textContaining('Dados insuficientes'), findsOneWidget);
    expect(find.textContaining('5,9'), findsNothing);
    api.error = const ApiException(403);
    await tester.pumpWidget(app(api, refresh: 2));
    await tester.pumpAndSettle();
    expect(find.textContaining('47'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
