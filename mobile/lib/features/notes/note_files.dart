import 'package:flutter/services.dart';
import '../../core/network/babybuddy_api.dart';

class NoteFiles {
  static const channel = MethodChannel('org.babybuddy.preview/note-files');
  Future<List<ApiUpload>> pick() async =>
      (await channel.invokeListMethod<dynamic>('pick') ?? [])
          .map(
            (value) =>
                ApiUpload.fromJson(Map<String, dynamic>.from(value as Map)),
          )
          .toList();
  Future<void> remove(ApiUpload file) =>
      channel.invokeMethod<void>('remove', file.path);
  Future<void> open(BabyBuddyApi api, Map<String, dynamic> attachment) async {
    final path = await channel.invokeMethod<String>(
      'downloadPath',
      attachment['name'],
    );
    if (path == null) throw StateError('Missing destination');
    await api.downloadAttachment(attachment['url'] as String, path);
    await channel.invokeMethod<void>('open', path);
  }
}
