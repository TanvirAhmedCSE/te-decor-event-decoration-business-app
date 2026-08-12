import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/company_viewmodel.dart';

class CompanyScreen extends StatelessWidget {
  final void Function(String msg, {bool error}) showToast;
  const CompanyScreen({super.key, required this.showToast});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CompanyViewModel()..load(),
      child: _CompanyView(showToast: showToast),
    );
  }
}

class _CompanyView extends StatefulWidget {
  final void Function(String msg, {bool error}) showToast;
  const _CompanyView({required this.showToast});

  @override
  State<_CompanyView> createState() => _CompanyViewState();
}

class _CompanyViewState extends State<_CompanyView> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _facebookCtrl = TextEditingController();
  final _instagramCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _aboutCtrl = TextEditingController();
  final _servicesCtrl = TextEditingController();

  PlatformFile? _pickedLogo;
  bool _formPrefilled = false;

  Future<void> _pickLogo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _pickedLogo = result.files.first);
    }
  }

  Future<void> _save(CompanyViewModel vm) async {
    final services = _servicesCtrl.text
        .split(",")
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final err = await vm.save(
      name: _nameCtrl.text,
      about: _aboutCtrl.text,
      phone: _phoneCtrl.text,
      email: _emailCtrl.text,
      address: _addressCtrl.text,
      facebook: _facebookCtrl.text,
      instagram: _instagramCtrl.text,
      whatsapp: _whatsappCtrl.text,
      services: services,
      logo: _pickedLogo,
    );
    if (!mounted) return;
    if (err == null) {
      widget.showToast("Company profile updated");
      setState(() => _pickedLogo = null);
    } else {
      widget.showToast(err, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CompanyViewModel>(
      builder: (ctx, vm, _) {
        if (vm.loading) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        if (vm.error != null) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline,
                  color: AppColors.error,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  vm.error!,
                  style: AppTextStyles.body.copyWith(color: AppColors.error),
                ),
              ],
            ),
          );
        }

        // Prefill form once, on first successful load
        if (!_formPrefilled && vm.company != null) {
          final company = vm.company!;
          _nameCtrl.text = company["name"] ?? "";
          _emailCtrl.text = company["email"] ?? "";
          _phoneCtrl.text = company["phone"] ?? "";
          _addressCtrl.text = company["address"] ?? "";
          _facebookCtrl.text = company["facebook"] ?? "";
          _instagramCtrl.text = company["instagram"] ?? "";
          _whatsappCtrl.text = company["whatsapp"] ?? "";
          _aboutCtrl.text = company["about"] ?? "";
          final services = (company["services"] as List?) ?? [];
          _servicesCtrl.text = services.join(", ");
          _formPrefilled = true;
        }

        final logoUrl = vm.company?["logoUrl"] as String?;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Company Profile", style: AppTextStyles.pageTitle),
            const SizedBox(height: 4),
            Text(
              "This information is shown to customers in the app",
              style: AppTextStyles.bodyMuted,
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //  Logo + basics
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _logoPicker(logoUrl),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          children: [
                            _gridRow([
                              _field(
                                "Name",
                                _nameCtrl,
                                icon: Icons.storefront_outlined,
                              ),
                              _field(
                                "Email",
                                _emailCtrl,
                                icon: Icons.mail_outline,
                              ),
                            ]),
                            _gridRow([
                              _field(
                                "Phone",
                                _phoneCtrl,
                                icon: Icons.call_outlined,
                              ),
                              _field(
                                "Address",
                                _addressCtrl,
                                icon: Icons.location_on_outlined,
                              ),
                            ]),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  _sectionLabel("Social & Contact"),
                  _gridRow([
                    _field(
                      "Facebook",
                      _facebookCtrl,
                      icon: Icons.facebook_outlined,
                    ),
                    _field(
                      "Instagram",
                      _instagramCtrl,
                      icon: Icons.camera_alt_outlined,
                    ),
                  ]),
                  _gridRow([
                    _field(
                      "WhatsApp",
                      _whatsappCtrl,
                      icon: Icons.chat_outlined,
                    ),
                    const SizedBox.shrink(),
                  ]),
                  const SizedBox(height: 4),
                  _sectionLabel("About"),
                  TextField(
                    controller: _aboutCtrl,
                    maxLines: 3,
                    style: AppTextStyles.body,
                    decoration: const InputDecoration(
                      hintText: "A short description of the business",
                    ),
                  ),
                  const SizedBox(height: 16),
                  _sectionLabel("Services (comma separated)"),
                  TextField(
                    controller: _servicesCtrl,
                    style: AppTextStyles.body,
                    decoration: const InputDecoration(
                      hintText:
                          "Wedding decor, Birthday setup, Corporate events",
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: 160,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: vm.saving ? null : () => _save(vm),
                      child: vm.saving
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Text("Save Changes"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 6),
      child: Text(text, style: AppTextStyles.title),
    );
  }

  Widget _gridRow(List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: children[0]),
          const SizedBox(width: 14),
          Expanded(child: children[1]),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {IconData? icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          style: AppTextStyles.body,
          decoration: InputDecoration(
            prefixIcon: icon != null
                ? Icon(icon, size: 19, color: AppColors.textSecondary)
                : null,
          ),
        ),
      ],
    );
  }

  Widget _logoPicker(String? logoUrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Logo", style: AppTextStyles.caption),
        const SizedBox(height: 6),
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: logoUrl != null && logoUrl.isNotEmpty
              ? Image.network(
                  logoUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, stack) => const Icon(
                    Icons.storefront_outlined,
                    color: AppColors.textSecondary,
                  ),
                )
              : const Icon(
                  Icons.storefront_outlined,
                  color: AppColors.textSecondary,
                  size: 30,
                ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 96,
          child: OutlinedButton(
            onPressed: _pickLogo,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            ),
            child: Text(
              _pickedLogo != null ? "Change" : "Upload",
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        if (_pickedLogo != null) ...[
          const SizedBox(height: 4),
          SizedBox(
            width: 96,
            child: Text(
              _pickedLogo!.name,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w400,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }
}
