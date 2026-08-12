import '../../core/session/session_manager.dart';

class AppShellRepository {
  Future<void> logout() async {
    // It handles:
    // clearing token & user,
    // clearing SharedPreferences,
    // disposing socket, clearing global vars for backward compat.
    await SessionManager.instance.clearSession();
  }
}
