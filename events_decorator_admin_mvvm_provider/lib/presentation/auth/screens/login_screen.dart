import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/login_viewmodel.dart';

class LoginScreen extends StatelessWidget {
  final VoidCallback onLoggedIn;
  const LoginScreen({super.key, required this.onLoggedIn});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LoginViewModel(),
      child: _LoginView(onLoggedIn: onLoggedIn),
    );
  }
}

class _LoginView extends StatefulWidget {
  final VoidCallback onLoggedIn;
  const _LoginView({required this.onLoggedIn});

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _loginEmailCtrl = TextEditingController();
  final _loginPasswordCtrl = TextEditingController();
  final _forgotEmailCtrl = TextEditingController();
  final _resetEmailCtrl = TextEditingController();
  final _resetCodeCtrl = TextEditingController();
  final _resetNewPasswordCtrl = TextEditingController();

  bool _loginPasswordVisible = false;
  bool _resetNewPasswordVisible = false;

  Future<void> _submitLogin(LoginViewModel vm) async {
    final success = await vm.login(
      _loginEmailCtrl.text.trim(),
      _loginPasswordCtrl.text,
    );
    if (mounted && success) {
      widget.onLoggedIn();
    }
  }

  Future<void> _submitReset(LoginViewModel vm) async {
    final success = await vm.resetPassword(
      email: _resetEmailCtrl.text.trim(),
      code: _resetCodeCtrl.text.trim(),
      newPassword: _resetNewPasswordCtrl.text,
    );
    if (success) {
      await Future.delayed(const Duration(milliseconds: 1200));
      if (mounted) vm.setForm(AuthFormType.login);
    }
  }

  Widget _input(
    TextEditingController c,
    String hint, {
    bool obscure = false,
    IconData? icon,
    Widget? suffixIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: c,
        obscureText: obscure,
        style: AppTextStyles.body,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: icon != null
              ? Icon(icon, size: 19, color: AppColors.textSecondary)
              : null,
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }

  Widget _passwordVisibilityToggle(bool visible, VoidCallback onToggle) {
    return IconButton(
      icon: Icon(
        visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        size: 19,
        color: AppColors.textSecondary,
      ),
      onPressed: onToggle,
    );
  }

  Widget _submitButton(String label, bool loading, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : Text(label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                //  Brand mark
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings_outlined,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  "Event Decorator Admin",
                  style: AppTextStyles.h1,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  "Manage packages, bookings & requests",
                  style: AppTextStyles.bodyMuted,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 26),

                //  Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.06),
                        blurRadius: 28,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Consumer<LoginViewModel>(
                    builder: (ctx, vm, _) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (vm.form == AuthFormType.login)
                            _buildLoginForm(vm),
                          if (vm.form == AuthFormType.forgot)
                            _buildForgotForm(vm),
                          if (vm.form == AuthFormType.reset)
                            _buildResetForm(vm),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _message(String text, {bool isError = false}) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            size: 16,
            color: isError ? AppColors.error : AppColors.success,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodyMuted.copyWith(
                color: isError ? AppColors.error : AppColors.success,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm(LoginViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Login", style: AppTextStyles.h2),
        const SizedBox(height: 4),
        Text("Sign in with your admin account", style: AppTextStyles.bodyMuted),
        const SizedBox(height: 18),
        _input(_loginEmailCtrl, "Email", icon: Icons.mail_outline),
        _input(
          _loginPasswordCtrl,
          "Password",
          obscure: !_loginPasswordVisible,
          icon: Icons.lock_outline,
          suffixIcon: _passwordVisibilityToggle(
            _loginPasswordVisible,
            () =>
                setState(() => _loginPasswordVisible = !_loginPasswordVisible),
          ),
        ),
        _submitButton("Login", vm.loginLoading, () => _submitLogin(vm)),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Center(
            child: TextButton(
              onPressed: () => vm.setForm(AuthFormType.forgot),
              child: const Text("Forgot password?"),
            ),
          ),
        ),
        _message(vm.loginError, isError: true),
      ],
    );
  }

  Widget _buildForgotForm(LoginViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Forgot Password", style: AppTextStyles.h2),
        const SizedBox(height: 4),
        Text(
          "Enter your email and we'll send you a reset code",
          style: AppTextStyles.bodyMuted,
        ),
        const SizedBox(height: 18),
        _input(_forgotEmailCtrl, "Email", icon: Icons.mail_outline),
        _submitButton(
          "Send Reset Code",
          vm.forgotLoading,
          () => vm.sendResetCode(_forgotEmailCtrl.text.trim()),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
                  onPressed: () => vm.setForm(AuthFormType.reset),
                  child: const Text("Already have a code?"),
                ),
                Text("  •  ", style: AppTextStyles.bodyMuted),
                TextButton(
                  onPressed: () => vm.setForm(AuthFormType.login),
                  child: const Text("Back to login"),
                ),
              ],
            ),
          ),
        ),
        _message(vm.forgotMessage),
      ],
    );
  }

  Widget _buildResetForm(LoginViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Reset Password", style: AppTextStyles.h2),
        const SizedBox(height: 4),
        Text(
          "Enter the code sent to your email and choose a new password",
          style: AppTextStyles.bodyMuted,
        ),
        const SizedBox(height: 18),
        _input(_resetEmailCtrl, "Email", icon: Icons.mail_outline),
        _input(_resetCodeCtrl, "OTP Code", icon: Icons.pin_outlined),
        _input(
          _resetNewPasswordCtrl,
          "New Password",
          obscure: !_resetNewPasswordVisible,
          icon: Icons.lock_outline,
          suffixIcon: _passwordVisibilityToggle(
            _resetNewPasswordVisible,
            () => setState(
              () => _resetNewPasswordVisible = !_resetNewPasswordVisible,
            ),
          ),
        ),
        _submitButton(
          "Reset Password",
          vm.resetLoading,
          () => _submitReset(vm),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Center(
            child: TextButton(
              onPressed: () => vm.setForm(AuthFormType.login),
              child: const Text("Back to login"),
            ),
          ),
        ),
        _message(vm.resetMessage),
      ],
    );
  }
}
