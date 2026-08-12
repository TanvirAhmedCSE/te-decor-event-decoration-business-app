import 'package:flutter/foundation.dart';
import '../../../core/session/session_manager.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../core/network/api_service.dart';

enum AuthFormType { login, forgot, reset }

class LoginViewModel extends ChangeNotifier {
  final AuthRepository _authRepo = AuthRepository();
  final SessionManager _session = SessionManager.instance;

  AuthFormType _form = AuthFormType.login;
  AuthFormType get form => _form;

  void setForm(AuthFormType form) {
    _form = form;
    notifyListeners();
  }

  //  login
  bool _loginLoading = false;
  String _loginError = "";
  bool get loginLoading => _loginLoading;
  String get loginError => _loginError;

  Future<bool> login(String email, String password) async {
    _loginLoading = true;
    _loginError = "";
    notifyListeners();
    try {
      final result = await _authRepo.login(email: email, password: password);
      await _session.saveSession(result.token, result.user);
      return true;
    } on ApiException catch (err) {
      _loginError = err.toString();
      return false;
    } finally {
      _loginLoading = false;
      notifyListeners();
    }
  }

  //  forgot
  bool _forgotLoading = false;
  String _forgotMessage = "";
  bool get forgotLoading => _forgotLoading;
  String get forgotMessage => _forgotMessage;

  Future<void> sendResetCode(String email) async {
    _forgotLoading = true;
    _forgotMessage = "";
    notifyListeners();
    try {
      _forgotMessage = await _authRepo.forgotPassword(email: email);
    } on ApiException catch (err) {
      _forgotMessage = err.toString();
    } finally {
      _forgotLoading = false;
      notifyListeners();
    }
  }

  //  reset
  bool _resetLoading = false;
  String _resetMessage = "";
  bool get resetLoading => _resetLoading;
  String get resetMessage => _resetMessage;

  Future<bool> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    _resetLoading = true;
    _resetMessage = "";
    notifyListeners();
    try {
      final msg = await _authRepo.resetPassword(
        email: email,
        code: code,
        newPassword: newPassword,
      );
      _resetMessage = "$msg Login now.";
      return true;
    } on ApiException catch (err) {
      _resetMessage = err.toString();
      return false;
    } finally {
      _resetLoading = false;
      notifyListeners();
    }
  }
}
