import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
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

  static Future<void> launch(String address) async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      await channel.invokeMethod<void>('open', address);
    } else if (!await launchUrl(
      Uri.parse(address),
      mode: LaunchMode.externalApplication,
    )) {
      throw StateError('Could not open browser');
    }
  }

  static Future<void> openSection(String address, String section) async {
    if (![
      'custom-activities',
      'resources/baths',
      'countdowns',
    ].contains(section)) {
      throw const FormatException('Invalid section');
    }
    await launch(
      BabyBuddyApi.normalizeAddress(
        address,
      ).replace(fragment: '/$section').toString(),
    );
  }

  static Future<void> open(String address, {String? recordId}) async {
    await launch(url(address, recordId: recordId).toString());
  }
}
