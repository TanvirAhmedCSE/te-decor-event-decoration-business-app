import 'package:flutter/foundation.dart';
import '../../../data/repositories/dashboard_repository.dart';

class DashboardViewModel extends ChangeNotifier {
  final DashboardRepository _repo = DashboardRepository();

  bool _loading = true;
  String? _error;
  int _totalBookings = 0;
  int _pendingBookings = 0;
  int _totalRequests = 0;
  double _totalRevenue = 0;
  int _totalReviews = 0;
  double _averageRating = 0;

  bool get loading => _loading;
  String? get error => _error;
  int get totalBookings => _totalBookings;
  int get pendingBookings => _pendingBookings;
  int get totalRequests => _totalRequests;
  double get totalRevenue => _totalRevenue;
  int get totalReviews => _totalReviews;
  double get averageRating => _averageRating;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final stats = await _repo.fetchStats();
      _totalBookings = stats.totalBookings;
      _pendingBookings = stats.pendingBookings;
      _totalRequests = stats.totalRequests;
      _totalRevenue = stats.totalRevenue;
      _totalReviews = stats.totalReviews;
      _averageRating = stats.averageRating;
    } catch (err) {
      _error = err.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
