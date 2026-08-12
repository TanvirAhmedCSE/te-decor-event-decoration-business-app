import '../../core/network/api_service.dart';

class FavoritesRepository {
  Future<List> fetchFavorites() async {
    return await apiFetch("/favorites");
  }

  Future<void> removeFavorite(String packageId) async {
    await apiFetch("/favorites/$packageId", method: "DELETE");
  }

  Future<void> createBooking({
    required String packageId,
    required String eventDate,
    required String venue,
    required int guestCount,
    String? note,
  }) async {
    await apiFetch(
      "/bookings",
      method: "POST",
      body: {
        "packageId": packageId,
        "eventDate": eventDate,
        "venue": venue,
        "guestCount": guestCount,
        "note": note,
      },
    );
  }
}
