import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/core/network/babybuddy_api.dart';
import 'package:babybuddy_mobile/features/notes/portable_note_files.dart';
import 'package:babybuddy_mobile/features/reminders/reminder_service.dart';
import 'package:babybuddy_mobile/features/reminders/notification_inbox.dart';

class MisreportedFile extends XFile {
  MisreportedFile(super.path);
  @override
  Future<int> length() async => 1;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'portable attachments own their draft copies and sanitize names',
    () async {
      final directory = await Directory.systemTemp.createTemp('notes-test-');
      addTearDown(() => directory.delete(recursive: true));
      final original = File('${directory.path}/original.txt');
      await original.writeAsString('Test note');
      final copy = await copyPickedAttachment(
        XFile(original.path),
        Directory('${directory.path}/cache'),
      );
      expect(copy.path, isNot(original.path));
      expect(await File(copy.path).readAsString(), 'Test note');
      expect(copy.size, 9);
      await File(copy.path).delete();
      expect(await original.readAsString(), 'Test note');
      expect(safeAttachmentName('../../photo.jpg'), '_.._photo.jpg');
    },
  );
  test(
    'portable file limit checks both reported size and streamed bytes',
    () async {
      final directory = await Directory.systemTemp.createTemp('notes-limit-');
      addTearDown(() => directory.delete(recursive: true));
      final original = File('${directory.path}/large.bin');
      final handle = await original.open(mode: FileMode.write);
      await handle.truncate(10000001);
      await handle.close();
      final root = Directory('${directory.path}/cache');
      await expectLater(
        copyPickedAttachment(XFile(original.path), root),
        throwsA(isA<ApiException>()),
      );
      await expectLater(
        copyPickedAttachment(MisreportedFile(original.path), root),
        throwsA(isA<ApiException>()),
      );
      expect(await root.list().toList(), isEmpty);
      expect(await original.exists(), true);
    },
  );
  for (final platform in [TargetPlatform.iOS, TargetPlatform.windows]) {
    test(
      'unsupported native reminders do not pretend to be enabled on $platform',
      () async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final api = BabyBuddyApi('https://example.invalid');
        addTearDown(api.close);
        final reminders = ReminderService(api);
        expect((await reminders.status())['supported'], false);
        await expectLater(reminders.setEnabled(true), throwsUnsupportedError);
        final inbox = NotificationInboxStore('test');
        addTearDown(inbox.dispose);
        await inbox.load();
        expect(inbox.failed, false);
        expect(inbox.items, isEmpty);
      },
    );
  }
}
