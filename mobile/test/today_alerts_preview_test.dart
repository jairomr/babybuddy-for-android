import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/app/app.dart';
import 'package:babybuddy_mobile/features/care/api_care_store.dart';
import 'support/countdown_fakes.dart';
import 'today_alerts_test.dart';
import 'milestone_test.dart' show row;
import 'support/summary_fakes.dart' show summaryNow;

class AlertPreviewApi extends AlertsApi {
  bool showDose = false;
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    if (path.startsWith('milestones/')) {
      return {
        'birth_date': '2026-08-01',
        'can_mark': true,
        'items': [
          {
            ...row(end: '2026-11-20', status: 'overdue'),
            'text': 'Mantém a cabeça firme',
          },
        ],
      };
    }
    if (path.startsWith('calendar/')) {
      return {
        'days': [
          {
            'in_month': true,
            'doses': [
              if (showDose)
                {
                  'id': 'soon',
                  'at': '2026-11-30T12:10:00',
                  'title': 'Remédio de teste',
                  'detail': '1 mL',
                  'treatment_id': 1,
                  'signature': 'test',
                  'can_confirm': true,
                  'taken_at': null,
                },
            ],
          },
        ],
      };
    }
    return super.request(path, json: json, form: form);
  }
}

class AlertPreviewCare extends ApiCareStore {
  AlertPreviewCare(super.api) : super(storage: CountdownMemoryStorage()) {
    childId = '7';
  }
  @override
  Map<String, String> get childNames => {'7': 'Criança de teste'};
  @override
  DateTime get serverNow => summaryNow;
}

void main() {
  for (final dark in [false, true]) {
    testWidgets('Today alert cards $dark', (tester) async {
      await tester.runAsync(() async {
        for (final e in {
          'Roboto': 'Roboto-Regular.ttf',
          'MaterialIcons': 'MaterialIcons-Regular.otf',
        }.entries) {
          await (FontLoader(e.key)..addFont(
                File(
                  '/sdks/flutter/bin/cache/artifacts/material_fonts/${e.value}',
                ).readAsBytes().then(ByteData.sublistView),
              ))
              .load();
        }
      });
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = AlertPreviewApi();
      addTearDown(api.close);
      final care = AlertPreviewCare(api);
      addTearDown(care.dispose);
      await care.storage.write('reminder-permission-offered-v1', {
        'offered': true,
      });
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('preview'),
          child: BabyBuddyApp(
            store: care,
            initialLocale: const Locale('pt'),
            initialTheme: dark ? ThemeMode.dark : ThemeMode.light,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final context = tester.element(find.byKey(const Key('preview')));
        await precacheImage(
          const AssetImage('assets/icons/breast.png'),
          context,
        );
      });
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('preview')),
        matchesGoldenFile(
          'previews/today-alerts-${dark ? 'dark' : 'light'}.png',
        ),
      );
      api.showDose = true;
      await tester.tap(find.byTooltip('Atualizar').first);
      await tester.pumpAndSettle();
      expect(find.text('Remédio de teste'), findsOneWidget);
      await expectLater(
        find.byKey(const Key('preview')),
        matchesGoldenFile(
          'previews/today-dose-alert-${dark ? 'dark' : 'light'}.png',
        ),
      );
      await tester.pumpWidget(const SizedBox());
    }, skip: !const bool.fromEnvironment('PREVIEW'));
  }
}
