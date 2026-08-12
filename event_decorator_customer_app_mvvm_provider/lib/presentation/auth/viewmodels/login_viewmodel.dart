import 'package:flutter/foundation.dart';
import '../../../core/session/session_manager.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../core/network/api_service.dart';

class LoginViewModel extends ChangeNotifier {
  final AuthRepository _authRepo = AuthRepository();
  final SessionManager _session = SessionManager.instance;

  bool _loading = false;
  String _error = "";

  bool get loading => _loading;
  String get error => _error;

  Future<bool> login(String email, String password) async {
    _loading = true;
    _error = "";
    notifyListeners();

    try {
      final result = await _authRepo.login(email: email, password: password);
      await _session.saveSession(result.token, result.user.toJson());
      return true;
    } on ApiException catch (err) {
      _error = err.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = "";
    notifyListeners();
  }
}
