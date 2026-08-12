import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/session/session_manager.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/profile_viewmodel.dart';
import '../../../core/network/api_service.dart';

class ProfileScreen extends StatelessWidget {
  final void Function(String msg, {bool error}) showToast;
  final VoidCallback onLogout;
  final VoidCallback onBackToHome;

  const ProfileScreen({
    super.key,
    required this.showToast,
    required this.onLogout,
    required this.onBackToHome,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProfileViewModel()..loadProfile(),
      child: _ProfileView(
        showToast: showToast,
        onLogout: onLogout,
        onBackToHome: onBackToHome,
      ),
    );
  }
}

enum ProfileTab { view, edit, password }

class _ProfileView extends StatefulWidget {
  final void Function(String msg, {bool error}) showToast;
  final VoidCallback onLogout;
  final VoidCallback onBackToHome;
  const _ProfileView({
    required this.showToast,
    required this.onLogout,
    required this.onBackToHome,
  });

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  ProfileTab _currentTab = ProfileTab.view;

  // Edit form
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  XFile? _pickedAvatar;
  bool _formPrefilled = false;

  // Change password form
  final _oldPasswordCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  String _passwordError = "";

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _pickedAvatar = image);
    }
  }

  Future<void> _saveProfile(ProfileViewModel vm) async {
    final err = await vm.saveProfile(
      name: _nameCtrl.text,
      phone: _phoneCtrl.text,
      avatar: _pickedAvatar,
    );
    if (!mounted) return;
    if (err == null) {
      widget.showToast("Profile updated successfully");
      setState(() => _pickedAvatar = null);
    } else {
      widget.showToast(err, error: true);
    }
  }

  Future<void> _changePassword(ProfileViewModel vm) async {
    if (_newPasswordCtrl.text != _confirmPasswordCtrl.text) {
      setState(() => _passwordError = "Passwords do not match");
      return;
    }
    if (_newPasswordCtrl.text.length < 6) {
      setState(() => _passwordError = "Password must be at least 6 characters");
      return;
    }
    setState(() => _passwordError = "");

    final err = await vm.changePassword(
      oldPassword: _oldPasswordCtrl.text,
      newPassword: _newPasswordCtrl.text,
    );
    if (!mounted) return;
    if (err == null) {
      widget.showToast("Password changed successfully");
      _oldPasswordCtrl.clear();
      _newPasswordCtrl.clear();
      _confirmPasswordCtrl.clear();
    } else {
      setState(() => _passwordError = err);
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Logout?", style: AppTextStyles.h2),
        content: Text(
          "Are you sure you want to logout?",
          style: AppTextStyles.bodyMuted,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text("Logout"),
          ),
        ],
      ),
    );
    if (confirm == true) {
      // Session clearing already handled by AppShellViewModel.logout()
      // which onLogout is wired to in app_shell.dart
      widget.onLogout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileViewModel>(
      builder: (ctx, vm, _) {
        // Prefill edit form once profile loads
        if (!_formPrefilled && vm.profile != null) {
          _nameCtrl.text = vm.profile!["name"] ?? "";
          _phoneCtrl.text = vm.profile!["phone"] ?? "";
          _formPrefilled = true;
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text("Profile"),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: widget.onBackToHome,
            ),
          ),
          body: vm.loading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : vm.error != null
              ? _ErrorState(message: vm.error!, onRetry: vm.loadProfile)
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //  Tab switcher
                      Row(
                        children: [
                          Expanded(child: _tabButton("View", ProfileTab.view)),
                          const SizedBox(width: 8),
                          Expanded(child: _tabButton("Edit", ProfileTab.edit)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _tabButton("Password", ProfileTab.password),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Tab content
                      if (_currentTab == ProfileTab.view) _buildViewTab(vm),
                      if (_currentTab == ProfileTab.edit) _buildEditTab(vm),
                      if (_currentTab == ProfileTab.password)
                        _buildPasswordTab(vm),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _tabButton(String label, ProfileTab tab) {
    final selected = _currentTab == tab;
    return Material(
      color: selected ? AppColors.primary : AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _currentTab = tab),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Center(
            child: Text(
              label,
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cardWrap({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildViewTab(ProfileViewModel vm) {
    final avatarUrl = context.watch<SessionManager>().user?["avatarUrl"];
    return _cardWrap(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (avatarUrl != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  avatarUrl,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, stack) => Container(
                    width: 80,
                    height: 80,
                    color: AppColors.surfaceMuted,
                    child: const Icon(
                      Icons.person_outline,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),

          _infoRow("Name", vm.profile?["name"] ?? "-"),
          _infoRow("Email", vm.profile?["email"] ?? "-"),
          _infoRow("Phone", vm.profile?["phone"] ?? "-"),
          _infoRow("Account Created", fmtDate(vm.profile?["createdAt"])),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: _logout,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
              ),
              child: const Text("Logout"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditTab(ProfileViewModel vm) {
    return _cardWrap(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Edit Profile", style: AppTextStyles.h2),
          const SizedBox(height: 14),
          _fieldLabel("Name"),
          TextField(
            controller: _nameCtrl,
            style: AppTextStyles.body,
            decoration: const InputDecoration(hintText: "Name"),
          ),
          const SizedBox(height: 12),
          _fieldLabel("Phone"),
          TextField(
            controller: _phoneCtrl,
            style: AppTextStyles.body,
            decoration: const InputDecoration(hintText: "Phone"),
          ),
          const SizedBox(height: 12),
          _fieldLabel("Avatar"),
          OutlinedButton(
            onPressed: _pickAvatar,
            child: Text(_pickedAvatar?.name ?? "Choose image"),
          ),
          if (_pickedAvatar != null) ...[
            const SizedBox(height: 6),
            Text(
              "Selected: ${_pickedAvatar!.name}",
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: vm.savingProfile ? null : () => _saveProfile(vm),
              child: vm.savingProfile
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : const Text("Save"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordTab(ProfileViewModel vm) {
    return _cardWrap(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Change Password", style: AppTextStyles.h2),
          const SizedBox(height: 14),
          _fieldLabel("Old Password"),
          TextField(
            controller: _oldPasswordCtrl,
            obscureText: true,
            style: AppTextStyles.body,
            decoration: const InputDecoration(hintText: "Old password"),
          ),
          const SizedBox(height: 12),
          _fieldLabel("New Password"),
          TextField(
            controller: _newPasswordCtrl,
            obscureText: true,
            style: AppTextStyles.body,
            decoration: const InputDecoration(hintText: "New password"),
          ),
          const SizedBox(height: 12),
          _fieldLabel("Confirm Password"),
          TextField(
            controller: _confirmPasswordCtrl,
            obscureText: true,
            style: AppTextStyles.body,
            decoration: const InputDecoration(hintText: "Confirm password"),
          ),
          if (_passwordError.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 16,
                  color: AppColors.error,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _passwordError,
                    style: AppTextStyles.bodyMuted.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: vm.savingPassword ? null : () => _changePassword(vm),
              child: vm.savingPassword
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : const Text("Update"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: AppTextStyles.caption),
    );
  }

  Widget _infoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(height: 2),
          Text(
            value ?? "-",
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 34),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: AppColors.error),
            ),
            const SizedBox(height: 14),
            OutlinedButton(onPressed: onRetry, child: const Text("Retry")),
          ],
        ),
      ),
    );
  }
}
