import 'dart:convert';
import '../../core/network/babybuddy_api.dart';

class InvalidPairingCode implements Exception {
  const InvalidPairingCode();
}

/// Untrusted QR input; no connection or persistence happens while parsing.
class AppPairing {
  const AppPairing(this.address, this.key, this.ingressCookie);
  final String address;
  final String key;
  final String? ingressCookie;

  factory AppPairing.manual(String address, String key) {
    final base = BabyBuddyApi.normalizeAddress(address);
    final token = key.trim();
    if (!RegExp(r'^[a-fA-F0-9]{40}$').hasMatch(token)) {
      throw const InvalidPairingCode();
    }
    return AppPairing(base.toString(), token, null);
  }

  factory AppPairing.fromQr(String raw) {
    try {
      const prefix = 'BABYBUDDY-LOGIN:';
      final text = raw.trim();
      if (text.length > 16384 || !text.startsWith(prefix)) {
        throw const InvalidPairingCode();
      }
      final value = jsonDecode(text.substring(prefix.length));
      if (value is! Map<String, dynamic> ||
          value['url'] is! String ||
          value['api_key'] is! String) {
        throw const InvalidPairingCode();
      }
      final parsed = AppPairing.manual(
        value['url'] as String,
        value['api_key'] as String,
      );
      final cookies = value['session_cookies'];
      if (cookies != null && cookies is! Map<String, dynamic>) {
        throw const InvalidPairingCode();
      }
      final ingress = cookies == null ? null : cookies['ingress_session'];
      if (ingress != null &&
          (ingress is! String ||
              ingress.isEmpty ||
              !RegExp(
                r'^[\x21-\x2B\x2D-\x3A\x3C-\x5B\x5D-\x7E]+$',
              ).hasMatch(ingress))) {
        throw const InvalidPairingCode();
      }
      return AppPairing(parsed.address, parsed.key, ingress as String?);
    } on FormatException {
      throw const InvalidPairingCode();
    }
  }
}
