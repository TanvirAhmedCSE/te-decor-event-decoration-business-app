import 'package:flutter/foundation.dart';
import '../../../data/repositories/custom_requests_repository.dart';
import '../../../core/network/api_service.dart';

class CustomRequestsListViewModel extends ChangeNotifier {
  final CustomRequestsRepository _repo = CustomRequestsRepository();

  bool _loading = true;
  String? _error;
  List _requests = [];
  String _statusFilter = "";
  final Set<String> _cancelling = {};

  bool get loading => _loading;
  String? get error => _error;
  List get requests => _requests;
  String get statusFilter => _statusFilter;
  bool isCancelling(String id) => _cancelling.contains(id);

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _requests = await _repo.fetchMyRequests(_statusFilter);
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

  Future<String?> cancelRequest(String id) async {
    _cancelling.add(id);
    notifyListeners();
    try {
      await _repo.cancelRequest(id);
      _requests.removeWhere((r) => r["id"] == id);
      return null;
    } on ApiException catch (err) {
      return err.toString();
    } finally {
      _cancelling.remove(id);
      notifyListeners();
    }
  }
}
