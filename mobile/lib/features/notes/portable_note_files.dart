import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/network/babybuddy_api.dart';

String safeAttachmentName(String name) {
  final clean = name
      .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_')
      .replaceAll(RegExp(r'^\.+'), '');
  return clean.isEmpty ? 'attachment' : clean;
}

/// Own durable copies: deleting a draft must never delete the user's original.
Future<ApiUpload> copyPickedAttachment(XFile source, Directory root) async {
  if (await source.length() <= 0 || await source.length() > 10000000) {
    throw const ApiException(422);
  }
  await root.create(recursive: true);
  final folder = await root.createTemp('draft-');
  final file = File(p.join(folder.path, safeAttachmentName(source.name)));
  final sink = file.openWrite();
  var size = 0;
  try {
    await for (final chunk in source.openRead()) {
      size += chunk.length;
      if (size > 10000000) throw const ApiException(422);
      sink.add(chunk);
    }
    await sink.close();
    if (size == 0) throw const ApiException(422);
    return ApiUpload(path: file.path, name: source.name, size: size);
  } catch (_) {
    await sink.close();
    await folder.delete(recursive: true);
    rethrow;
  }
}

class PortableNoteFiles {
  Future<Directory> root() async => Directory(
    p.join((await getApplicationSupportDirectory()).path, 'note-files'),
  );

  Future<List<ApiUpload>> pick() async {
    final selected = await openFiles();
    if (selected.length > 20) throw const ApiException(422);
    final copies = <ApiUpload>[];
    try {
      final directory = await root();
      for (final file in selected) {
        copies.add(await copyPickedAttachment(file, directory));
      }
      return copies;
    } catch (_) {
      for (final file in copies) {
        await remove(file);
      }
      rethrow;
    }
  }

  Future<void> remove(ApiUpload file) async {
    final directory = await root();
    if (!p.isWithin(directory.path, file.path)) return;
    final cached = File(file.path);
    if (await cached.exists()) await cached.delete();
  }

  Future<void> open(BabyBuddyApi api, Map<String, dynamic> attachment) async {
    final directory = await root();
    await directory.create(recursive: true);
    final folder = await directory.createTemp('download-');
    final path = p.join(
      folder.path,
      safeAttachmentName(attachment['name'] as String),
    );
    await api.downloadAttachment(attachment['url'] as String, path);
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final result = await OpenFilex.open(path);
      if (result.type != ResultType.done) {
        throw StateError('Could not open attachment');
      }
    } else if (!await launchUrl(Uri.file(path))) {
      throw StateError('Could not open attachment');
    }
  }
}
