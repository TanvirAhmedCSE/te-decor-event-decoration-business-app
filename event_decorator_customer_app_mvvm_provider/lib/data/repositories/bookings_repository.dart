import '../../core/network/api_service.dart';

class BookingsRepository {
  Future<List> fetchMyBookings(String statusFilter) async {
    final path =
        "/bookings/me${statusFilter.isNotEmpty ? "?status=$statusFilter" : ""}";
    return await apiFetch(path);
  }

  Future<void> cancelBooking(String id) async {
    await apiFetch("/bookings/$id", method: "DELETE");
  }
}
