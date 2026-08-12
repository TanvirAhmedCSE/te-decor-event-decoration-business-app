import 'package:flutter/foundation.dart';
import '../../../core/session/session_manager.dart';
import '../../../data/repositories/chat_repository.dart';

class ChatViewModel extends ChangeNotifier {
  final ChatRepository _repo = ChatRepository();
  final SessionManager _session = SessionManager.instance;

  bool _loadingThreads = true;
  String? _error;
  List _threads = [];

  String? _activeThreadUserId;
  List _messages = [];
  bool _loadingMessages = false;
  bool _sending = false;

  bool get loadingThreads => _loadingThreads;
  String? get error => _error;
  List get threads => _threads;
  String? get activeThreadUserId => _activeThreadUserId;
  List get messages => _messages;
  bool get loadingMessages => _loadingMessages;
  bool get sending => _sending;
  String? get currentUserId => _session.user?["id"];

  // Screen hooks for one-off UI reactions
  VoidCallback? onNewMessage;
  void Function(String error)? onSendError;
  VoidCallback? onMessageSent;

  void init() {
    _attachSocketListeners();
    loadThreads();
  }

  void _attachSocketListeners() {
    _session.socket?.on('receive_message', _onReceiveMessage);
  }

  void _onReceiveMessage(dynamic data) {
    final message = Map<String, dynamic>.from(data);

    if (_activeThreadUserId != null &&
        (message["senderId"] == _activeThreadUserId ||
            message["receiverId"] == _activeThreadUserId)) {
      _messages = [..._messages, message];
      notifyListeners();
      onNewMessage?.call();
    }

    _upsertThreadFromMessage(message);
  }

  void _upsertThreadFromMessage(dynamic message) {
    final isFromMe = message["senderId"] == currentUserId;
    final customerId = isFromMe ? message["receiverId"] : message["senderId"];
    if (customerId == null || customerId == currentUserId) return;

    final idx = _threads.indexWhere((t) => t["customer"]["id"] == customerId);
    if (idx != -1) {
      _threads[idx] = {..._threads[idx], "lastMessage": message};
      final updated = _threads.removeAt(idx);
      _threads.insert(0, updated);
      notifyListeners();
    } else {
      _threads.insert(0, {
        "customer": {
          "id": customerId,
          "name": "New message",
          "avatarUrl": null,
        },
        "lastMessage": message,
      });
      notifyListeners();
      // safe fallback: refresh full thread list so the real name comes through
      loadThreads();
    }
  }

  Map<String, dynamic>? get activeCustomer {
    if (_activeThreadUserId == null) return null;
    try {
      final t = _threads.firstWhere(
        (t) => t["customer"]["id"] == _activeThreadUserId,
      );
      return t["customer"];
    } catch (_) {
      return null;
    }
  }

  Future<void> loadThreads() async {
    _loadingThreads = true;
    _error = null;
    notifyListeners();
    try {
      _threads = await _repo.fetchThreads();
    } catch (err) {
      _error = err.toString();
    } finally {
      _loadingThreads = false;
      notifyListeners();
    }
  }

  Future<void> openThread(String userId) async {
    _activeThreadUserId = userId;
    _loadingMessages = true;
    _messages = [];
    notifyListeners();
    try {
      _messages = await _repo.fetchMessages(userId);
      onNewMessage?.call();
    } catch (err) {
      onSendError?.call(err.toString());
    } finally {
      _loadingMessages = false;
      notifyListeners();
    }
  }

  void sendMessage(String text) {
    final socket = _session.socket;
    if (text.isEmpty || _activeThreadUserId == null || socket == null) return;

    _sending = true;
    notifyListeners();

    socket.emitWithAck(
      'send_message',
      {"receiverId": _activeThreadUserId, "text": text},
      ack: (res) {
        _sending = false;
        notifyListeners();
        if (res != null && res["error"] != null) {
          onSendError?.call(res["error"]);
          return;
        }
        if (res != null && res["message"] != null) {
          onMessageSent?.call(); // receive_message listener adds the message
        }
      },
    );
  }

  @override
  void dispose() {
    _session.socket?.off('receive_message', _onReceiveMessage);
    super.dispose();
  }
}
