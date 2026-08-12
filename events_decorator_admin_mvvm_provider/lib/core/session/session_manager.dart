import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../network/api_service.dart';

class SessionManager extends ChangeNotifier {
  String? _token;
  Map<String, dynamic>? _user;
  io.Socket? _socket;

  String? get token => _token;
  Map<String, dynamic>? get user => _user;
  bool get isLoggedIn => _token != null && _user != null;
  io.Socket? get socket => _socket;

  static SessionManager? _instance;
  static SessionManager get instance => _instance ??= SessionManager();

  //  INIT (call from main.dart at startup)
  Future<void> init() async {
    await loadSavedSession();
  }

  //  LOAD / SAVE / CLEAR
  Future<void> loadSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString("admin_token");
    final userStr = prefs.getString("admin_user");
    _user = userStr != null ? jsonDecode(userStr) : null;
    notifyListeners();

    // Update global vars for backward compat with unconverted screens
    adminToken = _token;
    adminUser = _user;

    if (isLoggedIn) {
      initSocket();
    }
  }

  Future<void> saveSession(String token, Map<String, dynamic> user) async {
    _token = token;
    _user = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("admin_token", token);
    await prefs.setString("admin_user", jsonEncode(user));
    notifyListeners();

    adminToken = _token;
    adminUser = _user;

    initSocket();
  }

  Future<void> clearSession() async {
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("admin_token");
    await prefs.remove("admin_user");
    notifyListeners();

    adminToken = null;
    adminUser = null;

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

    appSocket = _socket; // backward compat for unconverted chat_screen.dart
  }

  void disposeSocket() {
    _socket?.clearListeners();
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    appSocket = null;
  }

  @override
  void dispose() {
    disposeSocket();
    super.dispose();
  }
}
