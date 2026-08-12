import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/reset_password_viewmodel.dart';
import '../widgets/auth_widgets.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;
  final VoidCallback onDone;
  const ResetPasswordScreen({
    super.key,
    required this.email,
    required this.onDone,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  late final _emailCtrl = TextEditingController(text: widget.email);
  final _codeCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    _newPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitReset(BuildContext context) async {
    final vm = context.read<ResetPasswordViewModel>();
    final success = await vm.resetPassword(
      email: _emailCtrl.text.trim(),
      code: _codeCtrl.text.trim(),
      newPassword: _newPasswordCtrl.text,
    );

    if (mounted && success) {
      // Show success message for 1.2s then return to login
      await Future.delayed(const Duration(milliseconds: 1200));
      if (mounted) widget.onDone();
    }
  }

  @override
  Widget build(BuildContext context) {
    return authCardScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Reset password", style: AppTextStyles.h2),
          const SizedBox(height: 4),
          Text(
            "Enter the code sent to your email and choose a new password",
            style: AppTextStyles.bodyMuted,
          ),
          const SizedBox(height: 18),
          authInput(_emailCtrl, "Email", icon: Icons.mail_outline),
          authInput(_codeCtrl, "6-digit code", icon: Icons.pin_outlined),
          authInput(
            _newPasswordCtrl,
            "New Password",
            obscure: true,
            icon: Icons.lock_outline,
          ),

          // Reset password button with ViewModel state
          Consumer<ResetPasswordViewModel>(
            builder: (ctx, vm, _) => authSubmitButton(
              "Reset Password",
              vm.loading,
              () => _submitReset(ctx),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Center(child: authTextLink("Back to login", widget.onDone)),
          ),

          // Message (success or error) from ViewModel
          Consumer<ResetPasswordViewModel>(
            builder: (ctx, vm, _) => authMessage(vm.message),
          ),
        ],
      ),
    );
  }
}
