import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../inbox/models/inbox_model.dart';
import '../../providers/inbox_provider.dart';
import 'api_service.dart';

/// Notifier providing live boolean connection status for WebSocket
final webSocketConnectedProvider = StateProvider<bool>((ref) => false);

/// Global callback for in-app alert banners when a real-time notification arrives
typedef NotificationCallback = void Function(InboxNotificationModel notification);

class WebSocketNotificationService {
  final Ref _ref;
  WebSocket? _socket;
  Timer? _reconnectTimer;
  Timer? _heartbeatTimer;
  Timer? _pollingFallbackTimer;
  bool _isDisposed = false;
  bool _isConnecting = false;
  int _reconnectAttempts = 0;

  static NotificationCallback? onNotificationReceived;

  WebSocketNotificationService(this._ref);

  /// Candidate WebSocket endpoints ordered by preference
  static const List<String> _endpoints = [
    'wss://api.yourearningpartner.com/socket.io/?EIO=4&transport=websocket',
    'wss://api.yourearningpartner.com/ws',
    'wss://api.yourearningpartner.com/notifications',
    'wss://api.yourearningpartner.com',
  ];

  int _endpointIndex = 0;

  /// Start WebSocket connection and background polling sync
  void connect() {
    if (_isDisposed) return;
    _startPollingFallback();
    _connectSocket();
  }

  Future<void> _connectSocket() async {
    if (_isConnecting || (_socket != null && _socket!.readyState == WebSocket.open)) {
      return;
    }

    _isConnecting = true;
    final uriStr = _endpoints[_endpointIndex % _endpoints.length];
    _endpointIndex++;

    try {
      debugPrint('--- [WS] Connecting to $uriStr (attempt #${_reconnectAttempts + 1})...');

      final token = ApiService.token;
      final cookie = ApiService.cookie;

      final headers = <String, dynamic>{
        'Origin': 'https://yourearningpartner.com',
        'User-Agent': 'YepAdmin-Flutter/1.0',
      };

      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
      if (cookie != null && cookie.isNotEmpty) {
        headers['Cookie'] = cookie;
      }

      final uri = Uri.parse(uriStr);
      final socket = await WebSocket.connect(
        uri.toString(),
        headers: headers,
      ).timeout(const Duration(seconds: 10));

      _socket = socket;
      _isConnecting = false;
      _reconnectAttempts = 0;

      _ref.read(webSocketConnectedProvider.notifier).state = true;
      debugPrint('--- [WS] Connected successfully to $uriStr');

      _startHeartbeat();

      // Listen to incoming messages from backend
      socket.listen(
        (data) => _handleIncomingMessage(data),
        onError: (error) {
          debugPrint('--- [WS] Socket stream error: $error');
          _handleDisconnect();
        },
        onDone: () {
          debugPrint('--- [WS] Socket connection closed by server');
          _handleDisconnect();
        },
        cancelOnError: true,
      );
    } catch (e) {
      debugPrint('--- [WS] Connection failed to $uriStr: $e');
      _isConnecting = false;
      _handleDisconnect();
    }
  }

  /// Handles both Socket.IO protocol packets and standard JSON WebSocket messages
  void _handleIncomingMessage(dynamic rawData) {
    if (rawData == null) return;
    final String message = rawData.toString().trim();
    if (message.isEmpty) return;

    try {
      // 1. Socket.IO Handshake packet: 0{"sid":"..."}
      if (message.startsWith('0')) {
        debugPrint('--- [WS] Socket.IO Engine Handshake acknowledged');
        final token = ApiService.token;
        if (token != null && token.isNotEmpty) {
          _send('40{"token":"$token"}');
        } else {
          _send('40');
        }
        return;
      }

      // 2. Socket.IO Ping -> respond with Pong
      if (message == '2') {
        _send('3');
        return;
      }

      // 3. Socket.IO Event: 42["event_name", {data}]
      if (message.startsWith('42')) {
        final jsonPart = message.substring(2);
        final decoded = jsonDecode(jsonPart);
        if (decoded is List && decoded.isNotEmpty) {
          final eventName = decoded[0].toString();
          final eventData = decoded.length > 1 ? decoded[1] : null;
          debugPrint('--- [WS] Received Socket.IO Event: $eventName');
          _processEvent(eventName, eventData);
        }
        return;
      }

      // 4. Standard JSON packet
      if (message.startsWith('{') && message.endsWith('}')) {
        final decoded = jsonDecode(message);
        if (decoded is Map<String, dynamic>) {
          final eventName = (decoded['event'] ?? decoded['type'] ?? 'notification').toString();
          final eventData = decoded['data'] ?? decoded;
          _processEvent(eventName, eventData);
        }
        return;
      }
    } catch (e) {
      debugPrint('--- [WS] Error parsing incoming WS payload: $e');
    }
  }

  /// Processes decoded event payloads and converts them to InboxNotificationModel
  void _processEvent(String eventName, dynamic data) {
    try {
      final lower = eventName.toLowerCase();
      // Handle known notification / order / message events
      if (lower.contains('notification') ||
          lower.contains('message') ||
          lower.contains('order') ||
          lower.contains('approval') ||
          lower.contains('user') ||
          lower.contains('alert')) {
        
        Map<String, dynamic> dataMap = {};
        if (data is Map<String, dynamic>) {
          dataMap = data;
        } else if (data is Map) {
          dataMap = Map<String, dynamic>.from(data);
        } else if (data is String) {
          try {
            final parsed = jsonDecode(data);
            if (parsed is Map) dataMap = Map<String, dynamic>.from(parsed);
          } catch (_) {}
        }

        NotificationType type = NotificationType.system;
        if (lower.contains('message') || lower.contains('chat')) {
          type = NotificationType.message;
        } else if (lower.contains('pay') || lower.contains('order')) {
          type = NotificationType.payment;
        } else if (lower.contains('approv') || lower.contains('user')) {
          type = NotificationType.approval;
        }

        final title = dataMap['title']?.toString() ??
            dataMap['subject']?.toString() ??
            (lower.contains('message') ? 'New Admin Message' : 'New Platform Alert');

        final body = dataMap['message']?.toString() ??
            dataMap['body']?.toString() ??
            dataMap['content']?.toString() ??
            'A new activity was detected on the platform.';

        final id = dataMap['_id']?.toString() ??
            dataMap['id']?.toString() ??
            'NOTIF-WS-${DateTime.now().millisecondsSinceEpoch}';

        final notif = InboxNotificationModel(
          id: id,
          title: title,
          message: body,
          type: type,
          timestamp: DateTime.now(),
          isRead: false,
        );

        // Push directly to Riverpod inbox notifications state
        _ref.read(inboxNotificationsProvider.notifier).addNotification(notif);
        debugPrint('--- [WS] Successfully dispatched dynamic notification: $title');

        // Notify UI banner listener
        onNotificationReceived?.call(notif);
      }
    } catch (e) {
      debugPrint('--- [WS] Error processing event $eventName: $e');
    }
  }

  void _send(String payload) {
    if (_socket != null && _socket!.readyState == WebSocket.open) {
      try {
        _socket!.add(payload);
      } catch (e) {
        debugPrint('--- [WS] Send error: $e');
      }
    }
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 25), (_) {
      if (_socket != null && _socket!.readyState == WebSocket.open) {
        _send('2'); // Socket.IO ping packet
      }
    });
  }

  /// Periodic background sync ensuring data is refreshed even if socket is reconnecting
  void _startPollingFallback() {
    _pollingFallbackTimer?.cancel();
    _pollingFallbackTimer = Timer.periodic(const Duration(seconds: 45), (_) {
      _ref.read(inboxNotificationsProvider.notifier).fetchNotifications();
    });
  }

  void _handleDisconnect() {
    _ref.read(webSocketConnectedProvider.notifier).state = false;
    _heartbeatTimer?.cancel();

    try {
      _socket?.close();
    } catch (_) {}
    _socket = null;

    if (_isDisposed) return;

    _reconnectAttempts++;
    final delaySeconds = (_reconnectAttempts * 3).clamp(3, 30);
    debugPrint('--- [WS] Will attempt reconnect in ${delaySeconds}s...');

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(Duration(seconds: delaySeconds), () {
      if (!_isDisposed) {
        _connectSocket();
      }
    });
  }

  void dispose() {
    _isDisposed = true;
    _reconnectTimer?.cancel();
    _heartbeatTimer?.cancel();
    _pollingFallbackTimer?.cancel();
    try {
      _socket?.close();
    } catch (_) {}
    _socket = null;
    _ref.read(webSocketConnectedProvider.notifier).state = false;
  }
}

/// Provider for managing WebSocket notification service instance
final webSocketNotificationServiceProvider = Provider<WebSocketNotificationService>((ref) {
  final service = WebSocketNotificationService(ref);
  ref.onDispose(() => service.dispose());
  return service;
});
