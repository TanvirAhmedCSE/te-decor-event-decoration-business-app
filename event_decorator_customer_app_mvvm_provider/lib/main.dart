import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/network/api_service.dart';
import 'core/session/session_manager.dart';
import 'core/theme/app_theme.dart';
import 'presentation/auth/viewmodels/login_viewmodel.dart';
import 'presentation/auth/screens/login_screen.dart';
import 'presentation/app_shell/viewmodels/app_shell_viewmodel.dart';
import 'presentation/app_shell/screens/app_shell.dart';
import 'presentation/packages/viewmodels/packages_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initHive();

  final sessionManager = SessionManager.instance;
  await sessionManager.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: sessionManager),
        ChangeNotifierProvider(create: (_) => LoginViewModel()),
        ChangeNotifierProvider(create: (_) => AppShellViewModel()),
        ChangeNotifierProvider(create: (_) => PackagesViewModel()),
      ],
      child: const EventDecorCustomerApp(),
    ),
  );
}

class EventDecorCustomerApp extends StatefulWidget {
  const EventDecorCustomerApp({super.key});
  @override
  State<EventDecorCustomerApp> createState() => _EventDecorCustomerAppState();
}

class _EventDecorCustomerAppState extends State<EventDecorCustomerApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Event Decorator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Watch SessionManager for login state
      home: Consumer<SessionManager>(
        builder: (ctx, session, _) {
          if (session.isLoggedIn) {
            // Show AppShell when logged in
            return AppShell(
              onLogout: () {
                // sessionManager will trigger rebuild via Consumer
                // Just need to let it rebuild
              },
            );
          } else {
            // Show LoginScreen when logged out
            return LoginScreen(
              onLoggedIn: () {
                // sessionManager will trigger rebuild via Consumer
              },
            );
          }
        },
      ),
    );
  }
}
