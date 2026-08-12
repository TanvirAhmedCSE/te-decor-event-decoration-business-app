import 'package:flutter/foundation.dart';
import '../../../data/repositories/reviews_repository.dart';
import '../../../core/network/api_service.dart';

class ReviewsViewModel extends ChangeNotifier {
  final ReviewsRepository _repo = ReviewsRepository();

  bool _loading = true;
  String? _error;
  List _reviews = [];

  bool get loading => _loading;
  String? get error => _error;
  List get reviews => _reviews;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _reviews = await _repo.fetchReviews();
    } catch (err) {
      _error = err.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> deleteReview(String id) async {
    try {
      await _repo.deleteReview(id);
      await load();
      return null; // success
    } on ApiException catch (err) {
      return err.toString();
    }
  }
}
