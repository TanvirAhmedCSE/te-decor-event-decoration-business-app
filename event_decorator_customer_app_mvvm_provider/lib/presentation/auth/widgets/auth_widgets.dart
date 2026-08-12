import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

Widget authInput(
  TextEditingController c,
  String hint, {
  bool obscure = false,
  TextInputType keyboardType = TextInputType.text,
  IconData? icon,
}) {
  if (obscure) {
    return _AuthObscureInput(
      controller: c,
      hint: hint,
      icon: icon,
      keyboardType: keyboardType,
    );
  }
  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextField(
      controller: c,
      keyboardType: keyboardType,
      style: AppTextStyles.body,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: icon != null
            ? Icon(icon, size: 20, color: AppColors.textSecondary)
            : null,
      ),
    ),
  );
}

class _AuthObscureInput extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final TextInputType keyboardType;

  const _AuthObscureInput({
    required this.controller,
    required this.hint,
    required this.keyboardType,
    this.icon,
  });

  @override
  State<_AuthObscureInput> createState() => _AuthObscureInputState();
}

class _AuthObscureInputState extends State<_AuthObscureInput> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: widget.controller,
        obscureText: !_visible,
        keyboardType: widget.keyboardType,
        style: AppTextStyles.body,
        decoration: InputDecoration(
          hintText: widget.hint,
          prefixIcon: widget.icon != null
              ? Icon(widget.icon, size: 20, color: AppColors.textSecondary)
              : null,
          suffixIcon: IconButton(
            icon: Icon(
              _visible
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 20,
              color: AppColors.textSecondary,
            ),
            onPressed: () => setState(() => _visible = !_visible),
          ),
        ),
      ),
    );
  }
}

Widget authSubmitButton(String label, bool loading, VoidCallback onPressed) {
  return SizedBox(
    width: double.infinity,
    height: 48,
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

Widget authTextLink(String label, VoidCallback onPressed) {
  return TextButton(onPressed: onPressed, child: Text(label));
}

Widget authMessage(String text, {bool isError = false}) {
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

Widget authCardScaffold({required Widget child}) {
  return Scaffold(
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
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
                  Icons.celebration_outlined,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                "Event Decorator",
                style: AppTextStyles.h1,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                "Make every occasion beautiful",
                style: AppTextStyles.bodyMuted,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 26),

              //  Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.06),
                      blurRadius: 28,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                child: child,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
