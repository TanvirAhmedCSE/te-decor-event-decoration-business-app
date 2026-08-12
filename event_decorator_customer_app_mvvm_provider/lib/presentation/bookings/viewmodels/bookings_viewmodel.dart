import 'package:flutter/foundation.dart';
import '../../../data/repositories/bookings_repository.dart';
import '../../../core/network/api_service.dart';

const List<String> kBookingStatuses = [
  "",
  "pending",
  "confirmed",
  "completed",
  "cancelled",
];

class BookingsViewModel extends ChangeNotifier {
  final BookingsRepository _repo = BookingsRepository();

  bool _loading = true;
  String? _error;
  List _bookings = [];
  String _statusFilter = "";
  final Set<String> _cancelling = {};

  bool get loading => _loading;
  String? get error => _error;
  List get bookings => _bookings;
  String get statusFilter => _statusFilter;
  bool isCancelling(String id) => _cancelling.contains(id);

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _bookings = await _repo.fetchMyBookings(_statusFilter);
    } catch (err) {
      _error = err.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void setStatusFilter(String status) {
    _statusFilter = status;
    load();
  }

  Future<String?> cancelBooking(String id) async {
    _cancelling.add(id);
    notifyListeners();
    try {
      await _repo.cancelBooking(id);
      _bookings.removeWhere((b) => b["id"] == id);
      return null;
    } on ApiException catch (err) {
      return err.toString();
    } finally {
      _cancelling.remove(id);
      notifyListeners();
    }
  }
}
