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
  final Set<String> _actionInFlight = {};

  bool get loading => _loading;
  String? get error => _error;
  List get bookings => _bookings;
  String get statusFilter => _statusFilter;

  bool isBusy(String id) => _actionInFlight.contains(id);

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _bookings = await _repo.fetchBookings(_statusFilter);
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

  Future<String?> doAction(String id, String action) async {
    _actionInFlight.add(id);
    notifyListeners();
    try {
      await _repo.doAction(id, action);
      await load();
      return null; // success
    } on ApiException catch (err) {
      return err.toString();
    } finally {
      _actionInFlight.remove(id);
      notifyListeners();
    }
  }
}
