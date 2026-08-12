import 'package:flutter/foundation.dart';
import '../../../data/repositories/reviews_repository.dart';
import '../../../core/network/api_service.dart';

class ReviewsViewModel extends ChangeNotifier {
  final ReviewsRepository _repo = ReviewsRepository();

  bool _loading = true;
  String? _error;
  List _packages = [];
  String? _selectedPackageId;
  List _reviews = [];

  bool get loading => _loading;
  String? get error => _error;
  List get packages => _packages;
  String? get selectedPackageId => _selectedPackageId;
  List get reviews => _reviews;

  Future<void> loadPackages() async {
    _loading = true;
    notifyListeners();
    try {
      _packages = await _repo.fetchPackages();
      if (_packages.isNotEmpty) {
        await loadReviews(_packages[0]["id"]);
      } else {
        _loading = false;
        notifyListeners();
      }
    } catch (err) {
      _error = err.toString();
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadReviews(String packageId) async {
    _selectedPackageId = packageId;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _reviews = await _repo.fetchReviews(packageId);
    } catch (err) {
      _error = err.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> submitReview({
    required String packageId,
    required int rating,
    String? comment,
  }) async {
    try {
      await _repo.submitReview(
        packageId: packageId,
        rating: rating,
        comment: comment,
      );
      await loadReviews(packageId);
      return null;
    } on ApiException catch (err) {
      return err.toString();
    }
  }
}
