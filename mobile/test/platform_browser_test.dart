import 'support/test_care_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/app.dart';
import 'package:babybuddy_mobile/core/platform_browser.dart';
import 'package:babybuddy_mobile/features/care/care_store.dart';

class PlatformStore extends TestCareStore {
  @override
  String get serverAddress => 'https://example.invalid/buddy/';
  @override
  List<CareEntry> get entries => [
    CareEntry(
      childId: 'bia',
      kind: CareKind.diaper,
      time: DateTime(2026, 11, 29),
      webRecordId: 'changes:12',
    ),
  ];
}

void main() {
  test('platform links keep configured server and web workspace routes', () {
    expect(
      PlatformBrowser.url('https://example.invalid/buddy').toString(),
      'https://example.invalid/buddy/',
    );
    expect(
      PlatformBrowser.url(
        'http://example.invalid:1234/buddy/',
        recordId: 'tummy-times:7',
      ).toString(),
      'http://example.invalid:1234/buddy/#/entries/tummy-times/7',
    );
    for (final value in ['https://other.invalid', '../notes:1', 'changes:0']) {
      expect(
        () => PlatformBrowser.url('https://example.invalid', recordId: value),
        throwsFormatException,
      );
    }
  });
  testWidgets(
    'journal opens platform and selected record through Android channel',
    (tester) async {
      final store = PlatformStore();
      addTearDown(store.dispose);
      final opened = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        PlatformBrowser.channel,
        (call) async {
          expect(call.method, 'open');
          opened.add(call.arguments as String);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          PlatformBrowser.channel,
          null,
        ),
      );
      await tester.pumpWidget(
        BabyBuddyApp(store: store, initialLocale: const Locale('pt')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Resumo').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Diário'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('open-platform')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('open-platform')));
      await tester.pumpAndSettle();
      expect(opened.single, 'https://example.invalid/buddy/');
      await tester.ensureVisible(find.text('Abrir na plataforma'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Abrir na plataforma'));
      await tester.pumpAndSettle();
      expect(opened.last, 'https://example.invalid/buddy/#/entries/changes/12');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        PlatformBrowser.channel,
        (_) async {
          throw PlatformException(code: 'browser_unavailable');
        },
      );
      await tester.tap(find.text('Abrir na plataforma'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Não foi possível abrir o navegador. Confira se há um navegador instalado.',
        ),
        findsOneWidget,
      );
    },
  );
}
