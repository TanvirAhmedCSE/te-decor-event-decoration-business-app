import 'package:flutter/foundation.dart';
import '../../../data/repositories/custom_requests_repository.dart';
import '../../../core/network/api_service.dart';

const List<String> kRequestStatuses = ["", "pending", "accepted", "rejected"];

class CustomRequestsViewModel extends ChangeNotifier {
  final CustomRequestsRepository _repo = CustomRequestsRepository();

  bool _loading = true;
  String? _error;
  List _requests = [];
  String _statusFilter = "";
  final Set<String> _actionInFlight = {};

  bool get loading => _loading;
  String? get error => _error;
  List get requests => _requests;
  String get statusFilter => _statusFilter;

  bool isBusy(String id) => _actionInFlight.contains(id);

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _requests = await _repo.fetchRequests(_statusFilter);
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
