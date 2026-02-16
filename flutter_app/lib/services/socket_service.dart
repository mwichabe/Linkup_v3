import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SocketService extends ChangeNotifier {
  static const String _serverUrl = 'https://linkupv3-backend.onrender.com';
  // static const String _serverUrl = 'https://api.linkup.app';

  IO.Socket? _socket;
  bool _isConnected = false;
  final _storage = const FlutterSecureStorage();

  // Callbacks
  final Map<String, List<Function(dynamic)>> _listeners = {};

  bool get isConnected => _isConnected;

  Future<void> connect() async {
    final token = await _storage.read(key: 'accessToken');
    if (token == null) return;

    _socket = IO.io(
        _serverUrl,
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .setAuth({'token': token})
            .enableAutoConnect()
            .enableReconnection()
            .setReconnectionDelay(1000)
            .setReconnectionAttempts(5)
            .build());

    _socket!.onConnect((_) {
      _isConnected = true;
      notifyListeners();
      debugPrint('✅ Socket connected');
    });

    _socket!.onDisconnect((_) {
      _isConnected = false;
      notifyListeners();
      debugPrint('❌ Socket disconnected');
    });

    _socket!.onConnectError((err) => debugPrint('Socket error: $err'));

    // Forward all registered events
    _listeners.forEach((event, cbs) {
      _socket!.on(event, (data) => cbs.forEach((cb) => cb(data)));
    });
  }

  void disconnect() {
    _socket?.disconnect();
    _socket = null;
    _isConnected = false;
  }

  void emit(String event, dynamic data) {
    _socket?.emit(event, data);
  }

  void on(String event, Function(dynamic) callback) {
    _listeners[event] ??= [];
    _listeners[event]!.add(callback);
    _socket?.on(event, callback);
  }

  void off(String event, Function(dynamic) callback) {
    _listeners[event]?.remove(callback);
    _socket?.off(event, callback);
  }

  // ─── Convenience methods ──────────────────────────────────────────────────
  void joinConversation(String id) => emit('join_conversation', id);
  void leaveConversation(String id) => emit('leave_conversation', id);

  void startTyping(String conversationId) =>
      emit('typing_start', {'conversationId': conversationId});

  void stopTyping(String conversationId) =>
      emit('typing_stop', {'conversationId': conversationId});

  void markMessageRead(String messageId, String conversationId) => emit(
      'message_read',
      {'messageId': messageId, 'conversationId': conversationId});

  void viewStory(String storyId, String authorId) =>
      emit('story_viewed', {'storyId': storyId, 'authorId': authorId});
}
