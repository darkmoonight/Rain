import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/data/datasources/json_isolate_parsers.dart';

/// Payloads are `snapshot` / `update` topic maps.
typedef LibreWxrWsPayloadHandler = void Function(
  String topic,
  Map<String, dynamic> data,
);

/// Reconnects with backoff; default topic is `weather-maps` and bbox topics stay on HTTP.
class LibreWxrWsClient {
  LibreWxrWsClient({
    this.url = AppConstants.libreWxrWsUrl,
    this.topics = const ['weather-maps'],
    required this.onPayload,
    this.onConnectionChanged,
  });

  final String url;
  final List<String> topics;
  final LibreWxrWsPayloadHandler onPayload;
  final void Function(bool connected)? onConnectionChanged;

  WebSocket? _socket;
  StreamSubscription<dynamic>? _subscription;
  Timer? _reconnectTimer;
  bool _disposed = false;
  bool _wanted = false;
  int _attempt = 0;
  bool _connected = false;
  int _generation = 0;

  void start() {
    if (_disposed) return;
    _wanted = true;
    _reconnectTimer?.cancel();
    unawaited(_connect());
  }

  void stop() {
    _wanted = false;
    _generation++;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    unawaited(_closeSocket());
  }

  void dispose() {
    _disposed = true;
    stop();
  }

  Future<void> _connect() async {
    if (_disposed || !_wanted) return;
    final generation = ++_generation;
    await _closeSocket();
    if (_disposed || !_wanted || generation != _generation) return;
    try {
      final uri = Uri.parse(url)
          .replace(queryParameters: {'topics': topics.join(',')});
      final socket = await WebSocket.connect(uri.toString())
          .timeout(const Duration(seconds: 15));
      if (_disposed || !_wanted || generation != _generation) {
        await socket.close();
        return;
      }
      socket.pingInterval = const Duration(seconds: 30);
      _socket = socket;
      _attempt = 0;
      _setConnected(true);
      _subscription = socket.listen(
        _onMessage,
        onError: (Object e, StackTrace st) {
          debugLogError('LibreWxrWsClient.onError', e, st);
          _onDisconnected();
        },
        onDone: _onDisconnected,
        cancelOnError: true,
      );
    } catch (e, st) {
      debugLogError('LibreWxrWsClient._connect', e, st);
      _setConnected(false);
      _scheduleReconnect();
    }
  }

  /// Frames this size or smaller are parsed on the caller isolate.
  static const int _uiJsonLimit = 2048;

  void _onMessage(dynamic raw) {
    if (raw is! String) return;
    if (raw.length <= _uiJsonLimit) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) _dispatch(asJsonMap(decoded));
      } catch (e, st) {
        debugLogError('LibreWxrWsClient._onMessage', e, st);
      }
      return;
    }
    unawaited(_handleMessage(raw));
  }

  Future<void> _handleMessage(String raw) async {
    try {
      final decoded = await decodeJsonMapInIsolate(raw);
      if (_disposed || !_wanted) return;
      _dispatch(decoded);
    } catch (e, st) {
      debugLogError('LibreWxrWsClient._onMessage', e, st);
    }
  }

  void _dispatch(Map<String, dynamic> decoded) {
    final type = decoded['type'] as String? ?? '';
    switch (type) {
      case 'snapshot':
      case 'update':
        final topic = decoded['topic'] as String? ?? '';
        final data = decoded['data'];
        if (topic.isEmpty || data is! Map) return;
        onPayload(topic, Map<String, dynamic>.from(data));
      case 'error':
        debugLogError(
          'LibreWxrWsClient.serverError',
          decoded['message'] ?? 'unknown',
          StackTrace.current,
        );
      default:
        break;
    }
  }

  void _onDisconnected() {
    _setConnected(false);
    unawaited(_closeSocket());
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_disposed || !_wanted) return;
    _reconnectTimer?.cancel();
    final exp = math.min(_attempt, 6);
    final delayMs =
        AppConstants.libreWxrWsReconnectMin.inMilliseconds * (1 << exp);
    final capped = math.min(
      delayMs,
      AppConstants.libreWxrWsReconnectMax.inMilliseconds,
    );
    _attempt++;
    _reconnectTimer = Timer(Duration(milliseconds: capped), () {
      if (_wanted && !_disposed) unawaited(_connect());
    });
  }

  Future<void> _closeSocket() async {
    await _subscription?.cancel();
    _subscription = null;
    final socket = _socket;
    _socket = null;
    if (socket != null) {
      try {
        await socket.close();
      } catch (e, st) {
        debugLogError('LibreWxrWsClient.close', e, st);
      }
    }
  }

  void _setConnected(bool value) {
    if (_connected == value) return;
    _connected = value;
    onConnectionChanged?.call(value);
  }
}
