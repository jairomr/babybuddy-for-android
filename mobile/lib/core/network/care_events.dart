import 'dart:async';
import 'dart:convert';

class CareEvent {
  const CareEvent(this.id, this.changed);
  final String id;
  final bool changed;
}

/// SSE parser with bounded lines/events. Comments are heartbeat-only.
Stream<CareEvent> decodeCareEvents(Stream<List<int>> bytes) async* {
  var event = '';
  var id = '';
  var size = 0;
  var line = StringBuffer();
  await for (final chunk in bytes.transform(utf8.decoder)) {
    for (final character in chunk.split('')) {
      if (++size > 8192) throw const FormatException('Oversized care event');
      if (character != '\n') {
        line.write(character);
        continue;
      }
      final text = line.toString().replaceFirst(RegExp(r'\r$'), '');
      line = StringBuffer();
      if (text.isEmpty) {
        if (event == 'auth-expired') throw const CareSessionExpired();
        if ((event == 'change' || event == 'ready') &&
            RegExp(r'^[a-f0-9]{64}$').hasMatch(id)) {
          yield CareEvent(id, event == 'change');
        }
        event = '';
        id = '';
        size = 0;
      } else if (text.startsWith('event:')) {
        event = text.substring(6).trim();
      } else if (text.startsWith('id:')) {
        id = text.substring(3).trim();
      }
    }
  }
}

class CareSessionExpired implements Exception {
  const CareSessionExpired();
}

/// Coalesces invalidations, serializes reads, and retries reads without replaying writes.
class CareEventWatcher {
  CareEventWatcher({
    required this.connect,
    required this.refresh,
    required this.onExpired,
    this.retryDelay = const Duration(seconds: 3),
  });
  final Stream<CareEvent> Function(String? lastId) connect;
  final Future<void> Function() refresh;
  final void Function() onExpired;
  final Duration retryDelay;
  StreamSubscription<CareEvent>? _subscription;
  Timer? _reconnect, _retry;
  bool _stopped = true, _running = false, _dirty = false;
  String? _lastId;
  int _failures = 0;

  void start() {
    if (!_stopped) return;
    _stopped = false;
    invalidate(); // A new process must reconcile even with no new event.
    _open();
  }

  void _open() {
    if (_stopped) return;
    var received = false;
    _subscription = connect(_lastId).listen(
      (event) {
        received = true;
        _failures = 0;
        _lastId = event.id;
        if (event.changed) invalidate();
      },
      onError: (Object error) {
        if (error is CareSessionExpired) {
          stop();
          onExpired();
        }
        // Other failures reconnect after onDone; no REST writes are retried.
      },
      onDone: () {
        if (!_stopped) {
          final delay = retryDelay * (1 << _failures);
          if (!received && _failures < 4) _failures++;
          _reconnect = Timer(delay, _open);
        }
      },
    );
  }

  void invalidate() {
    if (_stopped) return;
    _dirty = true;
    if (!_running && _retry == null) unawaited(_flush());
  }

  Future<void> _flush() async {
    _running = true;
    try {
      while (_dirty && !_stopped) {
        _dirty = false;
        try {
          await refresh();
        } on CareSessionExpired {
          stop();
          onExpired();
          break;
        } catch (_) {
          _dirty = true;
          _retry = Timer(retryDelay, () {
            _retry = null;
            if (!_stopped) unawaited(_flush());
          });
          break;
        }
      }
    } finally {
      _running = false;
    }
  }

  void stop() {
    _stopped = true;
    _reconnect?.cancel();
    _retry?.cancel();
    _retry = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
  }
}
