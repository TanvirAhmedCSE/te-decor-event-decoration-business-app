import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/register_viewmodel.dart';
import '../viewmodels/verify_email_viewmodel.dart';
import '../widgets/auth_widgets.dart';
import 'verify_email_screen.dart';

class RegisterScreen extends StatefulWidget {
  final void Function(String email) onVerified;
  const RegisterScreen({super.key, required this.onVerified});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitRegister(BuildContext context) async {
    if (_nameCtrl.text.isEmpty ||
        _emailCtrl.text.isEmpty ||
        _passwordCtrl.text.isEmpty) {
      _showError(context, "Name, email, and password required");
      return;
    }

    final vm = context.read<RegisterViewModel>();
    final success = await vm.register(
      name: _nameCtrl.text,
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      phone: _phoneCtrl.text.isEmpty ? null : _phoneCtrl.text,
    );

    if (mounted && success) {
      _goToVerify();
    }
  }

  void _goToVerify() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => VerifyEmailViewModel(),
          child: VerifyEmailScreen(
            email: _emailCtrl.text.trim(),
            onVerified: widget.onVerified,
          ),
        ),
      ),
    );
  }

  void _showError(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return authCardScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Create account", style: AppTextStyles.h2),
          const SizedBox(height: 4),
          Text(
            "A few details to get you started",
            style: AppTextStyles.bodyMuted,
          ),
          const SizedBox(height: 18),
          authInput(_nameCtrl, "Full Name", icon: Icons.person_outline),
          authInput(
            _emailCtrl,
            "Email",
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),
          authInput(
            _phoneCtrl,
            "Phone (optional)",
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
          ),
          authInput(
            _passwordCtrl,
            "Password",
            obscure: true,
            icon: Icons.lock_outline,
          ),

          // Register button with ViewModel state
          Consumer<RegisterViewModel>(
            builder: (ctx, vm, _) => authSubmitButton(
              "Register",
              vm.loading,
              () => _submitRegister(ctx),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Center(
              child: authTextLink(
                "Already have an account? Login",
                () => Navigator.pop(context),
              ),
            ),
          ),

          // Error message from ViewModel
          Consumer<RegisterViewModel>(
            builder: (ctx, vm, _) => authMessage(vm.error, isError: true),
          ),
        ],
      ),
    );
  }
}
