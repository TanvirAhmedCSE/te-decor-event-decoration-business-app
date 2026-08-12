import '../../core/network/api_service.dart';

class CustomRequestsRepository {
  Future<List> fetchRequests(String statusFilter) async {
    final path =
        "/custom-requests" +
        (statusFilter.isNotEmpty ? "?status=$statusFilter" : "");
    return await apiFetch(path);
  }

  Future<void> doAction(String id, String action) async {
    await apiFetch("/custom-requests/$id/$action", method: "PATCH");
  }
}
