import '../../core/session/session_manager.dart';

class AppShellRepository {
  Future<void> logout() async {
    // Clear session from SessionManager
    // This handles:
    // Clearing token & user,
    // Clearing Hive storage,
    // Disposing socket,
    // Clearing global vars for backward compat
    await SessionManager.instance.clearSession();
  }
}
