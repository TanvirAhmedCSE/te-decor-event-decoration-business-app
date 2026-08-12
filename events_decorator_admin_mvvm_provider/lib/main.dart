import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/session/session_manager.dart';
import 'core/theme/app_theme.dart';
import 'presentation/auth/screens/login_screen.dart';
import 'presentation/app_shell/screens/app_shell.dart';

void main() {
  runApp(const EventDecorAdminApp());
}

class EventDecorAdminApp extends StatefulWidget {
  const EventDecorAdminApp({super.key});

  @override
  State<EventDecorAdminApp> createState() => _EventDecorAdminAppState();
}

class _EventDecorAdminAppState extends State<EventDecorAdminApp> {
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await SessionManager.instance
        .init(); // loads session + starts socket if logged in
    setState(() => _checking = false);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: SessionManager.instance,
      child: MaterialApp(
        title: 'Event Decorator Admin',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: _checking
            ? const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(color: Color(0xFF6B3F4E)),
                ),
              )
            : Consumer<SessionManager>(
                builder: (ctx, session, _) {
                  if (session.isLoggedIn) {
                    return AppShell(
                      onLogout: () {
                        // session already cleared by whoever calls clearSession().
                        // Consumer rebuild handles navigation automatically.
                      },
                    );
                  }
                  return LoginScreen(
                    onLoggedIn: () {
                      // Consumer rebuild handles navigation automatically.
                    },
                  );
                },
              ),
      ),
    );
  }
}
