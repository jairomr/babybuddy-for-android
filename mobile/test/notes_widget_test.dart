import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/theme.dart';
import 'package:babybuddy_mobile/features/notes/notes_screen.dart';
import 'package:babybuddy_mobile/features/notes/notes_store.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/notes_fakes.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'notes groups tags, keeps pending files and supports removal undo in $dark',
      (tester) async {
        final api = NotesFakeApi();
        addTearDown(api.close);
        final files = FakeNoteFiles();
        final store = NotesStore(
          api,
          '7',
          id: '3',
          storage: NotesMemoryStorage(),
          files: files,
        );
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: careTheme(dark ? Brightness.dark : Brightness.light),
            home: NotesScreen(store: store, childName: 'Criança de teste'),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('note-save')).hitTestable(),
          findsOneWidget,
        );
        expect(find.text('Saúde'), findsOneWidget);
        expect(find.text('Tags gerais'), findsOneWidget);
        expect(find.text('Pediatra, retorno'), findsOneWidget);
        await tester.tap(find.widgetWithText(FilterChip, 'Exame'));
        await tester.pumpAndSettle();
        expect(store.tags, contains('Exame'));
        await tester.ensureVisible(find.text('Adicionar arquivos ou fotos'));
        await tester.tap(find.text('Adicionar arquivos ou fotos'));
        await tester.pumpAndSettle();
        expect(find.text('report.pdf'), findsOneWidget);
        expect(store.pending, hasLength(1));
        await tester.ensureVisible(find.text('receita.pdf'));
        await tester.tap(find.byTooltip('Remover anexo').first);
        await tester.pumpAndSettle();
        expect(store.removed, {8});
        await tester.tap(find.byTooltip('Desfazer remoção'));
        await tester.pumpAndSettle();
        expect(store.removed, isEmpty);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
