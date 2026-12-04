import 'care_events.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

class ApiUpload {
  const ApiUpload({required this.path, required this.name, required this.size});
  final String path, name;
  final int size;
  Map<String, dynamic> toJson() => {'path': path, 'name': name, 'size': size};
  factory ApiUpload.fromJson(Map<String, dynamic> value) => ApiUpload(
    path: value['path'] as String,
    name: value['name'] as String,
    size: value['size'] as int,
  );
}

class ApiException implements Exception {
  const ApiException(
    this.status, {
    this.uncertain = false,
    this.messages = const [],
  });
  final List<String> messages;
  final int status;
  final bool uncertain;
  @override
  String toString() => 'ApiException(status: $status, uncertain: $uncertain)';
}

/// A session belongs to exactly one configured server. Redirects never carry
/// credentials to another URL; passwords are used once and never persisted.
class BabyBuddyApi {
  BabyBuddyApi(String address, {HttpClient? client})
    : base = normalizeAddress(address),
      _client = client ?? HttpClient() {
    _client.connectionTimeout = const Duration(seconds: 15);
  }
  final Uri base;
  final HttpClient _client;
  final Map<String, Cookie> _cookies = {};
  String csrf = '';
  String language = 'pt-br';
  String? username;
  bool supportsCareEvents = false;

  static Uri normalizeAddress(String address) {
    var text = address.trim();
    if (!text.contains('://')) text = 'https://$text';
    final uri = Uri.parse(text);
    if (!['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw const FormatException('Invalid server address');
    }
    return uri.replace(path: '${uri.path.replaceAll(RegExp(r'/+$'), '')}/');
  }

  Map<String, dynamic> exportSession() => {
    'address': base.toString(),
    'cookies': _cookies.values.map((c) => c.toString()).toList(),
  };
  void importSession(Map<String, dynamic> value) {
    for (final raw in (value['cookies'] as List? ?? [])) {
      final cookie = Cookie.fromSetCookieValue(raw as String);
      _cookies[cookie.name] = cookie;
    }
  }

  Future<Uint8List?> picture(String path) async {
    try {
      final uri = base.resolve(path);
      final sameOrigin = uri.origin == base.origin;
      if (uri.userInfo.isNotEmpty ||
          (!sameOrigin && uri.scheme != 'https') ||
          !['http', 'https'].contains(uri.scheme)) {
        return null;
      }
      final request = await _client.getUrl(uri);
      request.followRedirects = false;
      request.headers.set(HttpHeaders.acceptHeader, 'image/*');
      if (sameOrigin) {
        for (final cookie in _cookies.values) {
          if ((!cookie.secure || uri.scheme == 'https') &&
              (cookie.expires == null ||
                  cookie.expires!.isAfter(DateTime.now())) &&
              uri.path.startsWith(cookie.path ?? '/')) {
            request.cookies.add(cookie);
          }
        }
      }
      final response = await request.close().timeout(
        const Duration(seconds: 15),
      );
      const maxBytes = 8 * 1024 * 1024;
      if (response.statusCode != 200 || response.contentLength > maxBytes) {
        await response.listen(null).cancel();
        return null;
      }
      final bytes = BytesBuilder(copy: false);
      await for (final chunk in response.timeout(const Duration(seconds: 15))) {
        if (bytes.length + chunk.length > maxBytes) return null;
        bytes.add(chunk);
      }
      return bytes.takeBytes();
    } catch (_) {
      // An unavailable profile photo must not prevent recording care.
      return null;
    }
  }

  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
  }) async {
    final write = json != null || form != null;
    try {
      final uri = base.resolve('api/v2/$path');
      if (uri.origin != base.origin || !uri.path.startsWith(base.path)) {
        throw const ApiException(400);
      }
      final req = await _client.openUrl(write ? 'POST' : 'GET', uri);
      req.followRedirects = false;
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');
      req.headers.set(HttpHeaders.acceptLanguageHeader, language);
      for (final cookie in _cookies.values) {
        if ((!cookie.secure || uri.scheme == 'https') &&
            (cookie.expires == null ||
                cookie.expires!.isAfter(DateTime.now())) &&
            uri.path.startsWith(cookie.path ?? '/')) {
          req.cookies.add(cookie);
        }
      }
      if (write) {
        req.headers.set('X-CSRFToken', csrf);
        req.headers.set('Origin', base.origin);
        req.headers.set('Referer', base.toString());
        final body = form == null
            ? jsonEncode(json)
            : form.entries
                  .map(
                    (e) =>
                        '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}',
                  )
                  .join('&');
        req.headers.contentType = form == null
            ? ContentType.json
            : ContentType(
                'application',
                'x-www-form-urlencoded',
                charset: 'utf-8',
              );
        // Django's WSGI request body reader requires a known content length.
        final bytes = utf8.encode(body);
        req.contentLength = bytes.length;
        req.add(bytes);
      }
      final response = await req.close().timeout(const Duration(seconds: 25));
      for (final cookie in response.cookies) {
        // Host-only storage: even a broad Domain attribute cannot leak to a
        // second server because this client rejects all external redirects.
        if (cookie.maxAge == 0) {
          _cookies.remove(cookie.name);
        } else {
          _cookies[cookie.name] = cookie;
        }
      }
      final body = await utf8.decoder
          .bind(response)
          .join()
          .timeout(const Duration(seconds: 25));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final messages = <String>[];
        if (response.statusCode == 400 || response.statusCode == 422) {
          try {
            final data = jsonDecode(body);
            final errors = data is Map ? data['errors'] : null;
            if (data is Map && data['detail'] is String) {
              messages.add(
                (data['detail'] as String)
                    .replaceAll(RegExp(r'<[^>]+>'), '')
                    .trim(),
              );
            }
            if (errors is Map) {
              for (final items in errors.values.whereType<List>()) {
                messages.addAll(
                  items
                      .whereType<String>()
                      .map((s) => s.replaceAll(RegExp(r'<[^>]+>'), '').trim())
                      .where((s) => s.isNotEmpty),
                );
              }
            }
          } on FormatException {
            /* Use the localized fallback for non-JSON responses. */
          }
        }
        throw ApiException(
          response.statusCode,
          messages: messages,
          uncertain: write && response.statusCode >= 500,
        );
      }
      try {
        return jsonDecode(body) as Map<String, dynamic>;
      } on FormatException {
        throw ApiException(502, uncertain: write);
      } on TypeError {
        throw ApiException(502, uncertain: write);
      }
    } on SocketException {
      throw ApiException(0, uncertain: write);
    } on TimeoutException {
      throw ApiException(0, uncertain: write);
    } on HandshakeException {
      throw const ApiException(495);
    } on HttpException {
      throw ApiException(0, uncertain: write);
    }
  }

  final Set<HttpClient> _eventClients = {};

  Stream<CareEvent> careEvents(String? lastId) async* {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    _eventClients.add(client);
    try {
      final uri = base.resolve('api/v2/care-events/');
      final request = await client.getUrl(uri);
      _authorize(request, uri);
      request.headers.set(HttpHeaders.acceptHeader, 'text/event-stream');
      if (lastId != null) request.headers.set('Last-Event-ID', lastId);
      final response = await request.close().timeout(
        const Duration(seconds: 25),
      );
      if ([401, 403].contains(response.statusCode)) {
        throw const CareSessionExpired();
      }
      if (response.statusCode != 200 ||
          response.headers.contentType?.mimeType != 'text/event-stream') {
        throw ApiException(response.statusCode);
      }
      yield* decodeCareEvents(response.timeout(const Duration(seconds: 30)));
    } finally {
      _eventClients.remove(client);
      client.close(force: true);
    }
  }

  void _authorize(HttpClientRequest request, Uri uri) {
    request.followRedirects = false;
    request.headers.set(HttpHeaders.acceptLanguageHeader, language);
    for (final cookie in _cookies.values) {
      if ((!cookie.secure || uri.scheme == 'https') &&
          (cookie.expires == null || cookie.expires!.isAfter(DateTime.now())) &&
          uri.path.startsWith(cookie.path ?? '/')) {
        request.cookies.add(cookie);
      }
    }
  }

  Future<Map<String, dynamic>> multipart(
    String path, {
    required Map<String, List<String>> fields,
    required List<ApiUpload> files,
    String fileField = 'attachments',
  }) async {
    if (files.length > 20 ||
        files.fold<int>(0, (total, file) => total + file.size) > 90000000) {
      throw const ApiException(422);
    }
    // Validate every file before opening a request. No partial upload on a missing draft.
    for (final file in files) {
      final length = await File(file.path).length();
      if (length != file.size || length <= 0 || length > 10000000) {
        throw const ApiException(422);
      }
    }
    final boundary = 'maria-morgana-${DateTime.now().microsecondsSinceEpoch}';
    String safe(String value) => value.replaceAll(RegExp(r'[\r\n"]'), '_');
    final headers = <List<int>>[];
    final body = StringBuffer();
    for (final field in fields.entries) {
      for (final value in field.value) {
        body.write(
          '--$boundary\r\nContent-Disposition: form-data; name="${safe(field.key)}"\r\n\r\n$value\r\n',
        );
      }
    }
    final prefix = utf8.encode(body.toString());
    final ending = utf8.encode('--$boundary--\r\n');
    var length = prefix.length + ending.length;
    for (final file in files) {
      final header = utf8.encode(
        '--$boundary\r\nContent-Disposition: form-data; name="${safe(fileField)}"; filename="${safe(file.name)}"\r\nContent-Type: application/octet-stream\r\n\r\n',
      );
      headers.add(header);
      length += header.length + file.size + 2;
    }
    HttpClientRequest? req;
    try {
      final uri = base.resolve('api/v2/$path');
      if (uri.origin != base.origin || !uri.path.startsWith(base.path)) {
        throw const ApiException(400);
      }
      req = await _client.postUrl(uri);
      _authorize(req, uri);
      req.headers.set('X-CSRFToken', csrf);
      req.headers.set('Origin', base.origin);
      req.headers.set('Referer', base.toString());
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');
      req.headers.contentType = ContentType(
        'multipart',
        'form-data',
        parameters: {'boundary': boundary},
      );
      req.contentLength = length;
      req.add(prefix);
      for (var i = 0; i < files.length; i++) {
        req.add(headers[i]);
        await req
            .addStream(File(files[i].path).openRead())
            .timeout(const Duration(minutes: 5));
        req.add([13, 10]);
      }
      req.add(ending);
      final response = await req.close().timeout(const Duration(minutes: 5));
      final text = await utf8.decoder
          .bind(response)
          .join()
          .timeout(const Duration(seconds: 30));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          response.statusCode,
          uncertain: response.statusCode >= 500,
        );
      }
      try {
        return jsonDecode(text) as Map<String, dynamic>;
      } catch (_) {
        throw const ApiException(502, uncertain: true);
      }
    } on ApiException {
      rethrow;
    } on HandshakeException {
      throw const ApiException(495);
    } catch (_) {
      req?.abort();
      throw const ApiException(0, uncertain: true);
    }
  }

  Future<void> downloadAttachment(
    String path,
    String destination, {
    int maxBytes = 25 * 1024 * 1024,
    void Function(int)? onProgress,
  }) async {
    final uri = base.resolve(path);
    if (uri.origin != base.origin ||
        uri.userInfo.isNotEmpty ||
        !['http', 'https'].contains(uri.scheme)) {
      throw const ApiException(400);
    }
    final file = File(destination);
    try {
      final req = await _client.getUrl(uri);
      _authorize(req, uri);
      final response = await req.close().timeout(const Duration(seconds: 30));
      if (response.statusCode != 200 || response.contentLength > maxBytes) {
        await response.listen(null).cancel();
        throw ApiException(
          response.statusCode == 200 ? 413 : response.statusCode,
        );
      }
      final sink = file.openWrite();
      var total = 0;
      try {
        await for (final chunk in response.timeout(
          const Duration(seconds: 30),
        )) {
          total += chunk.length;
          if (total > maxBytes) throw const ApiException(413);
          sink.add(chunk);
          onProgress?.call(total);
        }
        await sink.flush();
      } finally {
        await sink.close();
      }
    } catch (_) {
      if (await file.exists()) await file.delete();
      rethrow;
    }
  }

  Future<String?> profileLanguage() async {
    final data = await request('workspace/account/profile/');
    for (final field in data['fields'] as List) {
      if (field['name'] == 'language') return field['value'] as String?;
    }
    return null;
  }

  Future<void> saveProfileLanguage(String tag) async {
    // The profile endpoint accepts a complete form, not a partial update.
    final data = await request('workspace/account/profile/');
    final fields = data['fields'] as List;
    final languageField = fields.firstWhere((f) => f['name'] == 'language');
    final option = (languageField['options'] as List).firstWhere(
      (o) => (o['value'] as String).toLowerCase() == tag.toLowerCase(),
    );
    final values = <String, dynamic>{
      for (final field in fields) field['name'] as String: field['value'],
    };
    values['language'] = option['value'];
    await request('workspace/account/profile/', json: {'values': values});
  }

  Future<bool> session() async {
    final data = await request('session/');
    supportsCareEvents = data['care_events_supported'] == true;
    csrf = data['csrf_token'] as String;
    username = data['username'] as String?;
    return username != null;
  }

  Future<void> login(String user, String password) async {
    await session();
    await request(
      'session/login/',
      json: {'username': user.trim(), 'password': password},
    );
    if (!await session()) throw const ApiException(401);
  }

  Future<void> pair(String key, {String? ingressCookie}) async {
    _cookies.clear();
    if (ingressCookie != null) {
      _cookies['ingress_session'] = Cookie('ingress_session', ingressCookie)
        ..path = base.path
        ..secure = base.scheme == 'https';
    }
    try {
      await session();
      await request('session/connect/', json: {'key': key});
      if (!await session()) throw const ApiException(401);
    } catch (_) {
      _cookies.clear();
      csrf = '';
      username = null;
      rethrow;
    }
  }

  Future<void> logout() async {
    await request('session/logout/', json: {});
    _cookies.clear();
    csrf = '';
    username = null;
  }

  void close() {
    for (final client in _eventClients) {
      client.close(force: true);
    }
    _eventClients.clear();
    _client.close(force: true);
  }
}
