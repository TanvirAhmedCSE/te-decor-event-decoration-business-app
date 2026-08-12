import '../../core/network/api_service.dart';

class ChatRepository {
  Future<List> fetchThreads() async {
    return await apiFetch("/chat");
  }

  Future<List> fetchMessages(String userId) async {
    return await apiFetch("/chat/$userId");
  }
}
