import '../../core/network/api_service.dart';

class ChatRepository {
  Future<String> fetchAdminId() async {
    final res = await apiFetch("/chat/meta/admin-id");
    return res["id"] as String;
  }

  Future<List> fetchHistory(String adminId) async {
    return await apiFetch("/chat/$adminId");
  }

  Future<String> uploadImage(List<int> bytes, String fileName) async {
    final res = await apiFetch(
      "/chat/upload",
      method: "POST",
      isForm: true,
      fileBytes: {"image": bytes},
      fileNames: {"image": fileName},
    );
    return res["url"] as String;
  }
}
