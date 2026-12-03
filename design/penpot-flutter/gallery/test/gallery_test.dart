import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_design_gallery/main.dart';
import 'package:babybuddy_design_gallery/screen_registry.dart';
import 'package:babybuddy_design_gallery/generated/penpot/components/primary_button.dart';

void main() {
  setUpAll(() async {
    final loader = FontLoader('Roboto');
    for (final weight in ['Regular', 'Medium', 'Bold']) {
      loader.addFont(rootBundle.load('assets/fonts/Roboto-$weight.ttf'));
    }
    await loader.load();
    final icons = FontLoader('MaterialIcons');
    icons.addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });
  for (final width in [320.0, 430.0]) {
    testWidgets('Every exported screen lays out at $width px', (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final failures = <String>[];
      for (final entry in screenFactories.entries) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(child: entry.value((_) {})),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final error = tester.takeException();
        if (error != null) failures.add('${entry.key}: $error');
        await tester.pumpWidget(const SizedBox.shrink());
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
    });
  }
  testWidgets('Plus opens drawer and child profile has interval equivalence', (
    tester,
  ) async {
    await tester.pumpWidget(const DesignGallery());
    await tester.pumpAndSettle();
    await tester.tap(find.text('+').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Criança').last);
    await tester.pumpAndSettle();
    expect(find.text('3 h entre cada troca'), findsOneWidget);
    await tester.ensureVisible(find.text('+').last);
    await tester.tap(find.text('+').last);
    await tester.pumpAndSettle();
    expect(find.text('2 h 40 min entre cada troca'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Resizing a button preserves centered label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 160,
              child: PrimaryButton(label: 'Continuar'),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getCenter(find.text('Continuar')).dx,
      closeTo(tester.getCenter(find.byType(PrimaryButton)).dx, 0.1),
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('Render review artifacts from exported widgets', (tester) async {
    tester.view.physicalSize = const Size(430, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final name in ['home', 'profile', 'food', 'summary']) {
      final boundaryKey = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: RepaintBoundary(
                key: boundaryKey,
                child: screenFactories[name]!((_) {}),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final boundary =
            boundaryKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 1);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await Directory('/work/evidence').create(recursive: true);
        await File(
          '/work/evidence/flutter-$name.png',
        ).writeAsBytes(bytes!.buffer.asUint8List());
      });
      expect(tester.takeException(), isNull, reason: name);
    }
  });
}
