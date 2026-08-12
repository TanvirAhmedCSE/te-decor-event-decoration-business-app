import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/forgot_password_viewmodel.dart';
import '../viewmodels/reset_password_viewmodel.dart';
import '../widgets/auth_widgets.dart';
import 'reset_password_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final VoidCallback onDone;
  const ForgotPasswordScreen({super.key, required this.onDone});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitForgot(BuildContext context) async {
    final vm = context.read<ForgotPasswordViewModel>();
    final success = await vm.sendResetCode(_emailCtrl.text.trim());

    if (mounted && success) {
      _goToReset();
    }
  }

  void _goToReset() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => ResetPasswordViewModel(),
          child: ResetPasswordScreen(
            email: _emailCtrl.text.trim(),
            onDone: widget.onDone,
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
          Text("Forgot password", style: AppTextStyles.h2),
          const SizedBox(height: 4),
          Text(
            "Enter your email and we'll send you a reset code",
            style: AppTextStyles.bodyMuted,
          ),
          const SizedBox(height: 18),
          authInput(
            _emailCtrl,
            "Email",
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),

          // Send reset code button with ViewModel state
          Consumer<ForgotPasswordViewModel>(
            builder: (ctx, vm, _) => authSubmitButton(
              "Send Reset Code",
              vm.loading,
              () => _submitForgot(ctx),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Center(
              child: authTextLink(
                "Back to login",
                () => Navigator.pop(context),
              ),
            ),
          ),

          // Message (success or error) from ViewModel
          Consumer<ForgotPasswordViewModel>(
            builder: (ctx, vm, _) => authMessage(vm.message),
          ),
        ],
      ),
    );
  }
}
