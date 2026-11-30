import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/theme.dart';
import 'package:babybuddy_mobile/core/care_icon.dart';
import 'package:babybuddy_mobile/features/notes/notes_screen.dart';
import 'package:babybuddy_mobile/features/notes/notes_store.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';
import 'support/notes_fakes.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets('notes preview $dark', (tester) async {
      await tester.runAsync(() async {
        for (final entry in {
          'Roboto': 'Roboto-Regular.ttf',
          'MaterialIcons': 'MaterialIcons-Regular.otf',
        }.entries) {
          final loader = FontLoader(entry.key);
          loader.addFont(
            File(
              '/sdks/flutter/bin/cache/artifacts/material_fonts/${entry.value}',
            ).readAsBytes().then(ByteData.sublistView),
          );
          await loader.load();
        }
      });
      tester.view.physicalSize = const Size(390, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = NotesFakeApi();
      addTearDown(api.close);
      final store = NotesStore(
        api,
        '7',
        id: '3',
        storage: NotesMemoryStorage(),
        files: FakeNoteFiles(),
      );
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('notes-preview'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: careTheme(dark ? Brightness.dark : Brightness.light),
            home: NotesScreen(store: store, childName: 'Criança de teste'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final context = tester.element(find.byType(NotesScreen));
        for (final path in CareIcon.paths.values) {
          await precacheImage(AssetImage(path), context);
        }
      });
      await store.pick();
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('notes-preview')),
        matchesGoldenFile('previews/notes-${dark ? 'dark' : 'light'}.png'),
      );
      await tester.pumpWidget(const SizedBox());
    }, skip: !const bool.fromEnvironment('PREVIEW'));
  }
}
