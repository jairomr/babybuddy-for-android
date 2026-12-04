import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/app_updates/app_updates.dart';
import 'package:babybuddy_mobile/features/app_updates/app_updates_screen.dart';
import 'package:babybuddy_mobile/l10n/app_localizations.dart';

class DirectHttp extends HttpOverrides {}

Map<String, dynamic> release() => {
  'version_code': 38,
  'version_name': '3.2.0',
  'certificate_sha256': 'a',
  'sha256': 'b' * 64,
  'size': 3,
  'download_url': '/family/api/v2/app-releases/1/download/',
  'notes': 'Changes',
};

class FakeApi extends BabyBuddyApi {
  FakeApi() : super('https://example.test/family/');
  Map<String, dynamic>? update = release();
  String? lastPath;
  @override
  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    lastPath = path;
    return {'release': update};
  }
}

class FakeUpdates extends AppUpdateService {
  FakeUpdates() : super(FakeApi());
  Map<String, dynamic>? update = release();
  bool fail = false, allowed = true;
  int downloads = 0, installs = 0, settingsOpened = 0;
  @override
  Future<Map<String, dynamic>?> check() async {
    if (fail) throw Exception();
    installed = {'version_name': '3.1.5'};
    return update;
  }

  @override
  Future<bool> permission() async => allowed;
  @override
  Future<void> settings() async {
    settingsOpened++;
  }

  @override
  Future<File> download(
    Map<String, dynamic> release,
    void Function(int) progress,
  ) async {
    downloads++;
    progress(3);
    return File('/tmp/update.apk');
  }

  @override
  Future<void> install(File file, Map<String, dynamic> release) async {
    installs++;
    if (fail) throw Exception();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(AppUpdateService.channel, (call) async {
          if (call.method == 'installed') {
            return {
              'version_code': 37,
              'version_name': '3.1.5',
              'certificate_sha256': 'a',
            };
          }
          if (call.method == 'permission') return true;
          return null;
        });
  });
  test('checks installed version, certificate and server subpath', () async {
    final api = FakeApi();
    addTearDown(api.close);
    final service = AppUpdateService(api);
    expect((await service.check())!['version_code'], 38);
    expect(api.lastPath, contains('version_code=37&certificate_sha256=a'));
    expect(await service.permission(), isTrue);
    await service.settings();
    await service.install(File('/tmp/x'), release());
    api.update = null;
    expect(await service.check(), isNull);
  });
  test('rejects old, mismatched or unsafe release metadata', () async {
    final api = FakeApi();
    addTearDown(api.close);
    for (final change in [
      {'version_code': 37},
      {'version_code': '38'},
      {'certificate_sha256': 'other'},
      {'size': 0},
      {'size': 201 * 1024 * 1024},
      {'size': '3'},
      {'sha256': 'bad'},
      {'download_url': 'https://evil.test/file.apk'},
      {'download_url': '/outside/file.apk'},
      {'download_url': 'https://user@example.test/family/a.apk'},
    ]) {
      api.update = {...release(), ...change};
      await expectLater(AppUpdateService(api).check(), throwsFormatException);
    }
  });
  Future<void> show(WidgetTester tester, FakeUpdates service) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AppUpdatesScreen(service: service),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('permission return and install stay explicit', (tester) async {
    final service = FakeUpdates()..allowed = false;
    addTearDown(service.api.close);
    await show(tester, service);
    expect(find.text('Update available: 3.2.0'), findsOneWidget);
    await tester.tap(find.text('Download and install'));
    await tester.pumpAndSettle();
    expect(service.settingsOpened, 1);
    expect(service.downloads, 0);
    service.allowed = true;
    await tester.tap(find.text('Download and install'));
    await tester.pumpAndSettle();
    expect(service.downloads, 1);
    expect(service.installs, 1);
    service.fail = true;
    await tester.tap(find.text('Download and install'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Unable to check'), findsOneWidget);
  });
  testWidgets('empty, failure and retry states', (tester) async {
    final service = FakeUpdates()..update = null;
    addTearDown(service.api.close);
    await show(tester, service);
    expect(find.textContaining('No compatible update'), findsOneWidget);
    service.fail = true;
    await tester.tap(find.text('Check for updates'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Unable to check'), findsOneWidget);
    service.fail = false;
    service.update = release();
    await tester.tap(find.text('Check for updates'));
    await tester.pumpAndSettle();
    expect(find.text('Update available: 3.2.0'), findsOneWidget);
  });
  test('download stream reports progress and rejects oversized data', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      request.response.add([1, 2, 3, 4]);
      await request.response.close();
    });
    final api = BabyBuddyApi(
      'http://127.0.0.1:${server.port}',
      client: DirectHttp().createHttpClient(null),
    );
    addTearDown(api.close);
    final directory = await Directory.systemTemp.createTemp('apk-download');
    addTearDown(() => directory.delete(recursive: true));
    final path = '${directory.path}/update.apk';
    var total = 0;
    await api.downloadAttachment(
      '/file',
      path,
      maxBytes: 4,
      onProgress: (bytes) => total = bytes,
    );
    expect(total, 4);
    expect(await File(path).length(), 4);
    await expectLater(
      api.downloadAttachment('/file', path, maxBytes: 3),
      throwsA(isA<ApiException>()),
    );
    expect(await File(path).exists(), isFalse);
  });
}
