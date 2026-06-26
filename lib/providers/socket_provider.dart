import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SocketProvider with ChangeNotifier {
  IO.Socket? _socket;
  final _storage = const FlutterSecureStorage();

  bool _isConnected = false;
  bool get isConnected => _isConnected;

  List<Map<String, dynamic>> _messages = [];
  List<Map<String, dynamic>> get messages => _messages;

  void connect() async {
    final token = await _storage.read(key: 'access_token');
    if (token == null) return;

    _socket = IO.io('https://api.arxis-mobile.avilaops.com',
      IO.OptionBuilder()
        .setTransports(['websocket'])
        .setPath('/socket.io/')
        .setAuth({'token': token})
        .enableAutoConnect()
        .build()
    );

    _socket!.onConnect((_) {
      _isConnected = true;
      notifyListeners();
      print('Socket connected');
    });

    _socket!.onDisconnect((_) {
      _isConnected = false;
      notifyListeners();
      print('Socket disconnected');
    });

    _socket!.on('meeting:message-received', (data) {
      _messages.add(Map<String, dynamic>.from(data));
      notifyListeners();
    });
  }

  void joinRoom(String roomId, String userName) {
    _socket?.emit('meeting:join', {
      'roomId': roomId,
      'userName': userName,
    });
  }

  void sendMessage(String message) {
    _socket?.emit('meeting:send-message', {
      'message': message,
    });
  }

  void disconnect() {
    _socket?.disconnect();
    _socket = null;
    _isConnected = false;
    _messages = [];
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}
