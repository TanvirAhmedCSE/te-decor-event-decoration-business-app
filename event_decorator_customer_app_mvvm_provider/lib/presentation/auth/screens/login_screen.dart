import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/login_viewmodel.dart';
import '../viewmodels/register_viewmodel.dart';
import '../viewmodels/forgot_password_viewmodel.dart';
import '../widgets/auth_widgets.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoggedIn;
  const LoginScreen({super.key, required this.onLoggedIn});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitLogin(BuildContext context) async {
    final vm = context.read<LoginViewModel>();
    final success = await vm.login(_emailCtrl.text.trim(), _passwordCtrl.text);
    if (mounted && success) {
      widget.onLoggedIn();
    }
  }

  void _goToRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => RegisterViewModel()),
          ],
          child: RegisterScreen(
            onVerified: (email) {
              Navigator.of(context).popUntil((r) => r.isFirst);
              setState(() => _emailCtrl.text = email);
            },
          ),
        ),
      ),
    );
  }

  void _goToForgotPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ForgotPasswordViewModel()),
          ],
          child: ForgotPasswordScreen(
            onDone: () {
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return authCardScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Welcome back", style: AppTextStyles.h2),
          const SizedBox(height: 4),
          Text(
            "Login to continue booking your event",
            style: AppTextStyles.bodyMuted,
          ),
          const SizedBox(height: 18),
          authInput(_emailCtrl, "Email", icon: Icons.mail_outline),
          authInput(
            _passwordCtrl,
            "Password",
            obscure: true,
            icon: Icons.lock_outline,
          ),

          // Login button with ViewModel state
          Consumer<LoginViewModel>(
            builder: (ctx, vm, _) =>
                authSubmitButton("Login", vm.loading, () => _submitLogin(ctx)),
          ),

          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  authTextLink("Create account", _goToRegister),
                  Text("  •  ", style: AppTextStyles.bodyMuted),
                  authTextLink("Forgot password?", _goToForgotPassword),
                ],
              ),
            ),
          ),

          // Error message from ViewModel
          Consumer<LoginViewModel>(
            builder: (ctx, vm, _) => authMessage(vm.error, isError: true),
          ),
        ],
      ),
    );
  }
}
