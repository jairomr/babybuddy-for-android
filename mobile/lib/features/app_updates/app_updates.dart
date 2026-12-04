import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/network/babybuddy_api.dart';

class AppUpdateService {
  AppUpdateService(this.api);
  final BabyBuddyApi api;
  static const channel = MethodChannel('org.babybuddy.preview/app-updates');
  static bool get supported => Platform.isAndroid;
  Map<String, dynamic>? installed;

  Future<Map<String, dynamic>?> check() async {
    installed = Map<String, dynamic>.from(
      (await channel.invokeMapMethod<String, dynamic>('installed'))!,
    );
    final result = await api.request(
      'app-updates/?version_code=${installed!['version_code']}&certificate_sha256=${installed!['certificate_sha256']}',
    );
    final release = result['release'] as Map<String, dynamic>?;
    if (release == null) return null;
    if (release['version_code'] is! int ||
        release['version_code'] <= installed!['version_code'] ||
        release['certificate_sha256'] != installed!['certificate_sha256'] ||
        release['size'] is! int ||
        release['size'] <= 0 ||
        release['size'] > 200 * 1024 * 1024 ||
        !RegExp(
          r'^[a-f0-9]{64}$',
        ).hasMatch(release['sha256'] as String? ?? '')) {
      throw const FormatException('Invalid update metadata');
    }
    final uri = api.base.resolve(release['download_url'] as String);
    if (uri.origin != api.base.origin ||
        uri.userInfo.isNotEmpty ||
        !uri.path.startsWith(api.base.path)) {
      throw const FormatException('Invalid update URL');
    }
    return release;
  }

  Future<File> download(
    Map<String, dynamic> release,
    void Function(int) progress,
  ) async {
    final root = await getTemporaryDirectory();
    final directory = Directory('${root.path}/app-updates');
    await directory.create(recursive: true);
    final file = File('${directory.path}/update.apk');
    await api.downloadAttachment(
      release['download_url'] as String,
      file.path,
      maxBytes: release['size'] as int,
      onProgress: progress,
    );
    if (await file.length() != release['size']) {
      await file.delete();
      throw const FormatException('Incomplete update');
    }
    return file;
  }

  Future<bool> permission() async =>
      await channel.invokeMethod<bool>('permission') ?? false;
  Future<void> settings() => channel.invokeMethod<void>('settings');
  Future<void> install(File file, Map<String, dynamic> release) =>
      channel.invokeMethod<void>('install', {
        'path': file.path,
        'sha256': release['sha256'],
        'size': release['size'],
        'version_code': release['version_code'],
      });
}
