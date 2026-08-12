import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../network/api_service.dart';

class SessionManager extends ChangeNotifier {
  late Box<dynamic> _sessionBox;

  String? _token;
  Map<String, dynamic>? _user;
  io.Socket? _socket;

  // Properties
  String? get token => _token;
  Map<String, dynamic>? get user => _user;
  bool get isLoggedIn => _token != null && _user != null;
  io.Socket? get socket => _socket;

  //  SINGLETON for backward compat
  static SessionManager? _instance;
  static SessionManager get instance {
    return _instance ??= SessionManager();
  }

  //  INIT (call from main.dart after initHive)
  Future<void> init() async {
    _sessionBox = await Hive.openBox('session');
    await loadSavedSession();
  }

  //  LOAD / SAVE / CLEAR
  Future<void> loadSavedSession() async {
    _token = _sessionBox.get('customer_token') as String?;
    final userStr = _sessionBox.get('customer_user') as String?;
    _user = userStr != null ? jsonDecode(userStr) : null;
    notifyListeners();

    // Update global vars for backward compat with old screens
    customerToken = _token;
    customerUser = _user;

    // If session exists, init socket
    if (isLoggedIn) {
      initSocket();
    }
  }

  Future<void> saveSession(String token, Map<String, dynamic> user) async {
    _token = token;
    _user = user;
    await _sessionBox.put('customer_token', token);
    await _sessionBox.put('customer_user', jsonEncode(user));
    notifyListeners();

    // Update global vars for backward compat
    customerToken = _token;
    customerUser = _user;

    // Init socket on new login
    initSocket();
  }

  Future<void> clearSession() async {
    _token = null;
    _user = null;
    await _sessionBox.delete('customer_token');
    await _sessionBox.delete('customer_user');
    notifyListeners();

    // Clear global vars
    customerToken = null;
    customerUser = null;

    // Dispose socket on logout
    disposeSocket();
  }

  //  SOCKET LIFECYCLE
  void initSocket() {
    if (_socket != null) {
      _socket!.clearListeners();
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
    }

    if (_token == null) return;

    _socket = io.io(
      socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': _token})
          .disableAutoConnect()
          .enableForceNew()
          .build(),
    );
    _socket!.connect();

    // Update global appSocket for backward compat
    appSocket = _socket;
  }

  void disposeSocket() {
    _socket?.clearListeners();
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;

    // Update global appSocket
    appSocket = null;
  }

  @override
  void dispose() {
    disposeSocket();
    super.dispose();
  }
}
