import 'package:flutter/foundation.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../core/network/api_service.dart';

class VerifyEmailViewModel extends ChangeNotifier {
  final AuthRepository _authRepo = AuthRepository();

  bool _loading = false;
  String _error = "";

  bool get loading => _loading;
  String get error => _error;

  Future<bool> verifyEmail({
    required String email,
    required String code,
  }) async {
    _loading = true;
    _error = "";
    notifyListeners();

    try {
      await _authRepo.verifyEmail(email: email, code: code);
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
