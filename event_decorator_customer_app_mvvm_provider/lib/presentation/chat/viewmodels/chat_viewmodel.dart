import 'package:flutter/foundation.dart';
import '../../../core/session/session_manager.dart';
import '../../../data/repositories/chat_repository.dart';

class ChatViewModel extends ChangeNotifier {
  final ChatRepository _repo = ChatRepository();
  final SessionManager _session = SessionManager.instance;

  List _messages = [];
  bool _sending = false;
  bool _socketConnected = false;
  String? _adminId;

  List get messages => _messages;
  bool get sending => _sending;
  bool get socketConnected => _socketConnected;
  String? get currentUserId => _session.user?["id"];

  // Callback the screen can hook to auto-scroll on new messages
  VoidCallback? onNewMessage;

  void init() {
    _attachSocketListeners();
    _loadChatHistory();
  }

  void _attachSocketListeners() {
    final socket = _session.socket;
    _socketConnected = socket?.connected ?? false;

    socket?.on('connect', _onConnect);
    socket?.on('disconnect', _onDisconnect);
    socket?.on('receive_message', _onReceiveMessage);
  }

  void _onConnect(_) {
    _socketConnected = true;
    notifyListeners();
  }

  void _onDisconnect(_) {
    _socketConnected = false;
    notifyListeners();
  }

  void _onReceiveMessage(dynamic data) {
    final message = Map<String, dynamic>.from(data);
    _messages = [..._messages, message];
    notifyListeners();
    onNewMessage?.call();
  }

  Future<void> _loadChatHistory() async {
    try {
      _adminId = await _repo.fetchAdminId();
      _messages = await _repo.fetchHistory(_adminId!);
      notifyListeners();
      onNewMessage?.call();
    } catch (err) {
      // surfaced via returning null adminId; screen shows toast
      _loadFailed = true;
      notifyListeners();
    }
  }

  bool _loadFailed = false;
  bool get loadFailed => _loadFailed;

  Future<void> sendMessage({String? text, String? imageUrl}) async {
    final socket = _session.socket;
    if (((text == null || text.isEmpty) && imageUrl == null) ||
        socket == null) {
      return;
    }

    _sending = true;
    notifyListeners();

    socket.emitWithAck(
      'send_message',
      {
        "receiverId": "admin",
        "text": (text != null && text.isNotEmpty) ? text : null,
        "imageUrl": imageUrl,
      },
      ack: (res) {
        _sending = false;
        notifyListeners();
        if (res != null && res["error"] != null) {
          onSendError?.call(res["error"]);
          return;
        }
        if (res != null && res["message"] != null) {
          onMessageSent?.call();
        }
      },
    );
  }

  // Screen hooks for one-off UI reactions (toast, clear input)
  void Function(String error)? onSendError;
  VoidCallback? onMessageSent;

  Future<String?> uploadAndSendImage(List<int> bytes, String fileName) async {
    try {
      final imageUrl = await _repo.uploadImage(bytes, fileName);
      await sendMessage(imageUrl: imageUrl);
      return null;
    } catch (err) {
      return err.toString();
    }
  }

  @override
  void dispose() {
    final socket = _session.socket;
    socket?.off('connect', _onConnect);
    socket?.off('disconnect', _onDisconnect);
    socket?.off('receive_message', _onReceiveMessage);
    super.dispose();
  }
}
