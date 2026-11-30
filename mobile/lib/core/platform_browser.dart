import 'package:flutter/services.dart';
import 'network/babybuddy_api.dart';

/// Web navigation shares the configured server, never app cookies or passwords.
class PlatformBrowser {
  static const channel = MethodChannel('org.babybuddy.preview/browser');

  static Uri url(String address, {String? recordId}) {
    final base = BabyBuddyApi.normalizeAddress(address);
    if (recordId == null) return base;
    final match = RegExp(
      r'^([a-z][a-z-]*):([1-9][0-9]*)$',
    ).firstMatch(recordId);
    if (match == null) throw const FormatException('Invalid record ID');
    // Same hash route used by the current web workspace's entryPath().
    return base.replace(fragment: '/entries/${match[1]}/${match[2]}');
  }

  static Future<void> open(String address, {String? recordId}) async {
    await channel.invokeMethod<void>(
      'open',
      url(address, recordId: recordId).toString(),
    );
  }
}
