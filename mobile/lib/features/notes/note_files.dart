import 'package:flutter/foundation.dart';
import 'portable_note_files.dart';
import 'package:flutter/services.dart';
import '../../core/network/babybuddy_api.dart';

class NoteFiles {
  static const channel = MethodChannel('org.babybuddy.preview/note-files');
  final portable = PortableNoteFiles();
  bool get android => defaultTargetPlatform == TargetPlatform.android;
  Future<List<ApiUpload>> pick() async => !android
      ? portable.pick()
      : (await channel.invokeListMethod<dynamic>('pick') ?? [])
            .map(
              (value) =>
                  ApiUpload.fromJson(Map<String, dynamic>.from(value as Map)),
            )
            .toList();
  Future<void> remove(ApiUpload file) => android
      ? channel.invokeMethod<void>('remove', file.path)
      : portable.remove(file);
  Future<void> open(BabyBuddyApi api, Map<String, dynamic> attachment) async {
    if (!android) return portable.open(api, attachment);
    final path = await channel.invokeMethod<String>(
      'downloadPath',
      attachment['name'],
    );
    if (path == null) throw StateError('Missing destination');
    await api.downloadAttachment(attachment['url'] as String, path);
    await channel.invokeMethod<void>('open', path);
  }
}
