import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionStorage {
  const SessionStorage();
  static const _storage = FlutterSecureStorage();
  Future<Map<String, dynamic>?> read(String key) async {
    final value = await _storage.read(key: key);
    return value == null ? null : jsonDecode(value) as Map<String, dynamic>;
  }

  Future<void> write(String key, Map<String, dynamic> value) =>
      _storage.write(key: key, value: jsonEncode(value));
  Future<void> delete(String key) => _storage.delete(key: key);
}
