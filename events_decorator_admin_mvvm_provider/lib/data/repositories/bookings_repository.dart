import '../../core/network/api_service.dart';

class BookingsRepository {
  Future<List> fetchBookings(String statusFilter) async {
    final path =
        "/bookings" + (statusFilter.isNotEmpty ? "?status=$statusFilter" : "");
    return await apiFetch(path);
  }

  Future<void> doAction(String id, String action) async {
    await apiFetch("/bookings/$id/$action", method: "PATCH");
  }
}
