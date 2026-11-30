import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/care/child_avatar.dart';

void main() {
  testWidgets(
    'avatar shows photo and never retains previous child while loading',
    (tester) async {
      late Uint8List bytes;
      await tester.runAsync(() async {
        bytes = (await rootBundle.load(
          'assets/icons/breast.png',
        )).buffer.asUint8List();
      });
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChildAvatar(name: 'Ana', photo: Future.value(bytes)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsOneWidget);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: ChildAvatar(name: 'Bruno')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsNothing);
      expect(find.text('B'), findsOneWidget);
    },
  );
  testWidgets('missing or failed photo shows initial', (tester) async {
    final photo = Completer<Uint8List?>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChildAvatar(name: 'Ana', photo: photo.future),
        ),
      ),
    );
    await tester.pumpAndSettle();
    photo.completeError(Exception('unavailable'));
    await tester.pumpAndSettle();
    expect(find.text('A'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
