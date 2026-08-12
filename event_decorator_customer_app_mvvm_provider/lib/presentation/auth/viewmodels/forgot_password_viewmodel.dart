import 'package:flutter/foundation.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../core/network/api_service.dart';

class ForgotPasswordViewModel extends ChangeNotifier {
  final AuthRepository _authRepo = AuthRepository();

  bool _loading = false;
  String _message = "";

  bool get loading => _loading;
  String get message => _message;

  Future<bool> sendResetCode(String email) async {
    _loading = true;
    _message = "";
    notifyListeners();

    try {
      _message = await _authRepo.forgotPassword(email: email);
      return true;
    } on ApiException catch (err) {
      _message = err.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clearMessage() {
    _message = "";
    notifyListeners();
  }
}
