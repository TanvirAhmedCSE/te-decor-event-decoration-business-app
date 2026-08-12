import '../../core/network/api_service.dart';

class ReviewsRepository {
  Future<List> fetchReviews() async {
    return await apiFetch("/reviews");
  }

  Future<void> deleteReview(String id) async {
    await apiFetch("/reviews/$id", method: "DELETE");
  }
}
