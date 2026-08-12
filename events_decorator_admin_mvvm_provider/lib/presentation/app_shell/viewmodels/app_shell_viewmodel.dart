import 'package:flutter/foundation.dart';
import '../../../data/repositories/app_shell_repository.dart';

class AppShellViewModel extends ChangeNotifier {
  final AppShellRepository _repo = AppShellRepository();

  //  STATE
  String _activePage = "dashboard";
  String? _toastMsg;
  bool _toastError = false;

  //  GETTERS
  String get activePage => _activePage;
  String? get toastMsg => _toastMsg;
  bool get toastError => _toastError;

  //  NAVIGATION
  void navigateTo(String pageKey) {
    _activePage = pageKey;
    notifyListeners();
  }

  //  TOAST
  void showToast(String msg, {bool error = false}) {
    _toastMsg = msg;
    _toastError = error;
    notifyListeners();

    Future.delayed(const Duration(seconds: 3), () {
      if (_toastMsg == msg) {
        _toastMsg = null;
        notifyListeners();
      }
    });
  }

  //  LOGOUT
  Future<void> logout() async {
    await _repo.logout();
  }
}
