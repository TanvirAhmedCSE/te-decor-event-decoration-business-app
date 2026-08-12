import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/network/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/packages_viewmodel.dart';
import '../../common/widgets/fullscreen_image_viewer.dart';

class PackagesScreen extends StatelessWidget {
  final void Function(String msg, {bool error}) showToast;
  const PackagesScreen({super.key, required this.showToast});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PackagesViewModel()..load(),
      child: _PackagesView(showToast: showToast),
    );
  }
}

class _PackagesView extends StatefulWidget {
  final void Function(String msg, {bool error}) showToast;
  const _PackagesView({required this.showToast});

  @override
  State<_PackagesView> createState() => _PackagesViewState();
}

class _PackagesViewState extends State<_PackagesView> {
  final _titleCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  String? _category;
  final _descriptionCtrl = TextEditingController();
  bool _isFeatured = false;
  List<PlatformFile> _pickedImages = [];

  Future<void> _pickImages() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
      withData: true,
    );
    if (result != null) {
      setState(() => _pickedImages = result.files);
    }
  }

  Future<void> _addPackage(PackagesViewModel vm) async {
    final err = await vm.addPackage(
      title: _titleCtrl.text,
      price: _priceCtrl.text,
      category: _category,
      isFeatured: _isFeatured,
      description: _descriptionCtrl.text,
      images: _pickedImages,
    );
    if (!mounted) return;
    if (err == null) {
      widget.showToast("Package added");
      setState(() {
        _titleCtrl.clear();
        _priceCtrl.clear();
        _category = null;
        _descriptionCtrl.clear();
        _isFeatured = false;
        _pickedImages = [];
      });
    } else {
      widget.showToast(err, error: true);
    }
  }

  Future<void> _deletePackage(PackagesViewModel vm, String id) async {
    final confirmed = await _confirm("Delete this package?");
    if (!confirmed) return;
    final err = await vm.deletePackage(id);
    if (!mounted) return;
    if (err == null) {
      widget.showToast("Package deleted");
    } else {
      widget.showToast(err, error: true);
    }
  }

  Future<void> _editPackage(PackagesViewModel vm, Map pkg) async {
    final titleCtrl = TextEditingController(text: pkg["title"] ?? "");
    final priceCtrl = TextEditingController(text: "${pkg["price"] ?? ""}");
    String? editCategory = pkg["category"];

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text("Edit Package", style: AppTextStyles.h2),
          content: SizedBox(
            width: 340,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dialogField("Title", titleCtrl),
                const SizedBox(height: 12),
                _dialogField(
                  "Price",
                  priceCtrl,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  initialValue: editCategory,
                  style: AppTextStyles.body,
                  decoration: const InputDecoration(hintText: "Category"),
                  items: vm.categories
                      .map(
                        (c) => DropdownMenuItem(
                          value: c["value"],
                          child: Text(c["label"]!),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setDialogState(() => editCategory = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );

    if (saved != true) return;
    final err = await vm.updatePackage(
      id: pkg["id"],
      title: titleCtrl.text,
      price: priceCtrl.text,
      category: editCategory,
    );
    if (!mounted) return;
    if (err == null) {
      widget.showToast("Package updated");
    } else {
      widget.showToast(err, error: true);
    }
  }

  Widget _dialogField(
    String label,
    TextEditingController ctrl, {
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      style: AppTextStyles.body,
      decoration: InputDecoration(hintText: label),
    );
  }

  Future<bool> _confirm(String message) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(message, style: AppTextStyles.h2),
        content: Text("This can't be undone.", style: AppTextStyles.bodyMuted),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
    return result == true;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PackagesViewModel>(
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

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Packages", style: AppTextStyles.pageTitle),
            const SizedBox(height: 4),
            Text(
              "Bookable decor packages shown to customers",
              style: AppTextStyles.bodyMuted,
            ),
            const SizedBox(height: 18),

            //  add form panel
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
                  Text("Add Package", style: AppTextStyles.title),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _labeled(
                          "Title",
                          TextField(
                            controller: _titleCtrl,
                            style: AppTextStyles.body,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(
                                Icons.label_outline,
                                size: 19,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _labeled(
                          "Price",
                          TextField(
                            controller: _priceCtrl,
                            keyboardType: TextInputType.number,
                            style: AppTextStyles.body,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(
                                Icons.payments_outlined,
                                size: 19,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _labeled(
                          "Category",
                          DropdownButtonFormField<String?>(
                            initialValue: _category,
                            style: AppTextStyles.body,
                            hint: const Text("Select category"),
                            items: vm.categories
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c["value"],
                                    child: Text(c["label"]!),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _category = v),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _labeled(
                          "Featured",
                          DropdownButtonFormField<bool>(
                            initialValue: _isFeatured,
                            style: AppTextStyles.body,
                            items: const [
                              DropdownMenuItem(value: false, child: Text("No")),
                              DropdownMenuItem(value: true, child: Text("Yes")),
                            ],
                            onChanged: (v) =>
                                setState(() => _isFeatured = v ?? false),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _labeled(
                    "Description",
                    TextField(
                      controller: _descriptionCtrl,
                      maxLines: 2,
                      style: AppTextStyles.body,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _labeled(
                    "Images (up to 8)",
                    OutlinedButton.icon(
                      onPressed: _pickImages,
                      icon: const Icon(Icons.image_outlined, size: 18),
                      label: Text(
                        _pickedImages.isEmpty
                            ? "Choose images"
                            : "${_pickedImages.length} image(s) selected",
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: 170,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: vm.submitting ? null : () => _addPackage(vm),
                      child: vm.submitting
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Text("Add Package"),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            //  table panel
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
                  Text("All Packages", style: AppTextStyles.title),
                  const SizedBox(height: 14),
                  if (vm.packages.isEmpty)
                    _EmptyRow(
                      icon: Icons.shopping_bag_outlined,
                      text: "No packages yet",
                    )
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(
                            label: Text(
                              "Image",
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              "Title",
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              "Price",
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              "Category",
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              "Featured",
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              "Actions",
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                        ],
                        rows: vm.packages.map<DataRow>((p) {
                          final images = (p["images"] as List?) ?? [];
                          return DataRow(
                            cells: [
                              DataCell(
                                images.isNotEmpty
                                    ? GestureDetector(
                                        onTap: () => FullscreenImageViewer.open(
                                          context,
                                          imageUrls: images
                                              .map<String>(
                                                (img) =>
                                                    img["imageUrl"] as String,
                                              )
                                              .toList(),
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: Image.network(
                                            images[0]["imageUrl"],
                                            width: 42,
                                            height: 42,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      )
                                    : Container(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceMuted,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.image_outlined,
                                          size: 18,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                              ),
                              DataCell(
                                Text(
                                  p["title"] ?? "",
                                  style: AppTextStyles.body,
                                ),
                              ),
                              DataCell(
                                Text(
                                  "৳${p["price"] ?? ""}",
                                  softWrap: false,
                                  overflow: TextOverflow.visible,
                                  style: AppTextStyles.body.copyWith(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  categoryLabel(p["category"], vm.categories),
                                  style: AppTextStyles.body,
                                ),
                              ),
                              DataCell(
                                p["isFeatured"] == true
                                    ? _featuredBadge()
                                    : Text(
                                        "No",
                                        style: AppTextStyles.bodyMuted,
                                      ),
                              ),
                              DataCell(
                                Row(
                                  children: [
                                    TextButton(
                                      onPressed: () => _editPackage(vm, p),
                                      child: const Text("Edit"),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          _deletePackage(vm, p["id"]),
                                      style: TextButton.styleFrom(
                                        foregroundColor: AppColors.error,
                                      ),
                                      child: const Text("Delete"),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }).toList(),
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

  Widget _featuredBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        "Yes",
        style: AppTextStyles.caption.copyWith(
          color: const Color(0xFF8A6A22),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _labeled(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _EmptyRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _EmptyRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 26),
          const SizedBox(height: 8),
          Text(text, style: AppTextStyles.bodyMuted),
        ],
      ),
    );
  }
}
