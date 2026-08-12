import '../../core/network/api_service.dart';

class PackagesData {
  final List packages;
  final List<Map<String, String>> categories;
  final Set<String> favoriteIds;
  const PackagesData({
    required this.packages,
    required this.categories,
    required this.favoriteIds,
  });
}

class PackagesRepository {
  Future<PackagesData> fetchPackages() async {
    final results = await Future.wait([
      apiFetch("/packages"),
      fetchCategories(),
      apiFetch("/favorites"),
    ]);
    final favorites = results[2] as List;
    return PackagesData(
      packages: results[0] as List,
      categories: results[1] as List<Map<String, String>>,
      favoriteIds: favorites.map<String>((p) => p["id"] as String).toSet(),
    );
  }

  Future<void> addFavorite(String packageId) async {
    await apiFetch(
      "/favorites",
      method: "POST",
      body: {"packageId": packageId},
    );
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
