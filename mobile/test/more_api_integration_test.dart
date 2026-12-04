import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/more/more_store.dart';

void main() {
  const address = String.fromEnvironment('MORE_API_TEST_URL');
  test(
    'real profile, stock operations and generated private PDF',
    () async {
      final api = BabyBuddyApi(address);
      addTearDown(api.close);
      await api.login('more-test', 'isolated-more-test');
      expect((await api.profileLanguage())?.toLowerCase(), 'pt-br');
      await api.saveProfileLanguage('en-US');
      expect((await api.profileLanguage())?.toLowerCase(), 'en-us');
      await api.saveProfileLanguage('pt-BR');
      final dashboard = await api.request('dashboard/');
      final id = '${(dashboard['children'] as List).single['id']}';
      final profile = MoreStore(api, id, 'workspace/resources/children/$id/');
      addTearDown(profile.dispose);
      await profile.load();
      expect(profile.error, isNull);
      expect(await profile.saveProfile({'first_name': 'Updated Menu'}), isTrue);
      await profile.load();
      expect(
        (profile.data!['fields'] as List).firstWhere(
          (f) => f['name'] == 'first_name',
        )['value'],
        'Updated Menu',
      );
      final photo = File('assets/legacy_icons/wet.png');
      expect(
        await profile.saveProfile(
          {},
          picture: ApiUpload(
            path: photo.path,
            name: 'child.png',
            size: await photo.length(),
          ),
        ),
        isTrue,
      );
      await profile.load();
      expect(
        (profile.data!['fields'] as List).firstWhere(
          (f) => f['name'] == 'picture',
        )['file_url'],
        isNotEmpty,
      );
      final stock = MoreStore(api, id, 'children/$id/diaper-inventory/');
      addTearDown(stock.dispose);
      await stock.load();
      expect(stock.error, isNull);
      final size = (stock.data!['sizes'] as List).first['id'];
      expect(
        await stock.write('${stock.path}profile/', {
          'size': size,
          'alert_days': 3,
        }),
        isTrue,
      );
      expect(
        await stock.write('${stock.path}stock/', {
          'size': size,
          'quantity': 20,
          'operation': 'set',
          'note': 'Isolated integration',
        }),
        isTrue,
      );
      expect(stock.data!['balance'], 20);
      expect(
        await stock.write('${stock.path}stock/', {
          'size': size,
          'quantity': 5,
          'operation': 'add',
          'note': '',
        }),
        isTrue,
      );
      expect(stock.data!['balance'], 25);
      final reports = MoreStore(api, id, 'pdf-reports/?child_id=$id');
      addTearDown(reports.dispose);
      await reports.load();
      expect(reports.error, isNull);
      expect(
        await reports.write('pdf-reports/', {
          'child_id': int.parse(id),
          'days': 7,
          'end_date': reports.data!['today'],
          'language': 'en',
        }),
        isTrue,
      );
      Map? report;
      for (var i = 0; i < 30; i++) {
        await reports.load();
        report = (reports.data!['reports'] as List).first as Map;
        if (report['status'] == 'ready' || report['status'] == 'failed') break;
        await Future<void>.delayed(const Duration(seconds: 2));
      }
      expect(report!['status'], 'ready');
      final dir = await Directory.systemTemp.createTemp('more-pdf-');
      addTearDown(() => dir.delete(recursive: true));
      final path = '${dir.path}/report.pdf';
      await api.downloadAttachment(
        'api/v2/pdf-reports/${report['id']}/download/',
        path,
      );
      final bytes = await File(path).openRead(0, 5).expand((b) => b).toList();
      expect(String.fromCharCodes(bytes), '%PDF-');
    },
    skip: address.isEmpty,
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
