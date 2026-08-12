import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/verify_email_viewmodel.dart';
import '../widgets/auth_widgets.dart';

class VerifyEmailScreen extends StatefulWidget {
  final String email;
  final void Function(String email) onVerified;
  const VerifyEmailScreen({
    super.key,
    required this.email,
    required this.onVerified,
  });

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  late final _emailCtrl = TextEditingController(text: widget.email);
  final _codeCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitVerify(BuildContext context) async {
    final vm = context.read<VerifyEmailViewModel>();
    final success = await vm.verifyEmail(
      email: _emailCtrl.text.trim(),
      code: _codeCtrl.text.trim(),
    );

    if (mounted && success) {
      widget.onVerified(_emailCtrl.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return authCardScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Verify your email", style: AppTextStyles.h2),
          const SizedBox(height: 4),
          Text(
            "Check your email for the verification code. It expires in 10 minutes.",
            style: AppTextStyles.bodyMuted,
          ),
          const SizedBox(height: 18),
          authInput(
            _emailCtrl,
            "Email (read-only)",
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),
          authInput(_codeCtrl, "6-digit code", icon: Icons.pin_outlined),

          // Verify button with ViewModel state
          Consumer<VerifyEmailViewModel>(
            builder: (ctx, vm, _) => authSubmitButton(
              "Verify",
              vm.loading,
              () => _submitVerify(ctx),
            ),
          ),

          // Error message from ViewModel
          Consumer<VerifyEmailViewModel>(
            builder: (ctx, vm, _) => authMessage(vm.error, isError: true),
          ),
        ],
      ),
    );
  }
}
