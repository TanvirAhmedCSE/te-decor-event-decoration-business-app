import 'package:flutter/foundation.dart';
import '../../../data/repositories/app_shell_repository.dart';

class AppShellViewModel extends ChangeNotifier {
  final AppShellRepository _repo = AppShellRepository();

  //  STATE
  int _currentIndex = 0;
  String? _toastMsg;
  bool _toastError = false;
  bool _chatFullScreen = false;

  //  GETTERS
  int get currentIndex => _currentIndex;
  String? get toastMsg => _toastMsg;
  bool get toastError => _toastError;
  bool get chatFullScreen => _chatFullScreen;

  //  NAVIGATION
  void navigateTo(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  void toggleChatFullScreen() {
    _chatFullScreen = !_chatFullScreen;
    notifyListeners();
  }

  //  TOAST
  void showToast(String msg, {bool error = false}) {
    _toastMsg = msg;
    _toastError = error;
    notifyListeners();

    // Auto-dismiss after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (_toastMsg == msg) {
        _toastMsg = null;
        notifyListeners();
      }
    });
  }

  void clearToast() {
    _toastMsg = null;
    notifyListeners();
  }

  //  LOGOUT
  Future<void> logout() async {
    await _repo.logout();
    // SessionManager already cleared by repo
    // onLogout callback will handle navigation
  }
}
