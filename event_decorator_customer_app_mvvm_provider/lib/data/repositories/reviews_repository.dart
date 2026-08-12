import '../../core/network/api_service.dart';

class ReviewsRepository {
  Future<List> fetchPackages() async {
    return await apiFetch("/packages");
  }

  Future<List> fetchReviews(String packageId) async {
    return await apiFetch("/reviews?packageId=$packageId");
  }

  Future<void> submitReview({
    required String packageId,
    required int rating,
    String? comment,
  }) async {
    await apiFetch(
      "/reviews",
      method: "POST",
      body: {"packageId": packageId, "rating": rating, "comment": comment},
    );
  }
}
