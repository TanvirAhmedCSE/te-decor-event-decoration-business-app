import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/network/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/gallery_viewmodel.dart';
import '../../common/widgets/fullscreen_image_viewer.dart';

class GalleryScreen extends StatelessWidget {
  final void Function(String msg, {bool error}) showToast;
  const GalleryScreen({super.key, required this.showToast});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GalleryViewModel()..load(),
      child: _GalleryView(showToast: showToast),
    );
  }
}

class _GalleryView extends StatefulWidget {
  final void Function(String msg, {bool error}) showToast;
  const _GalleryView({required this.showToast});

  @override
  State<_GalleryView> createState() => _GalleryViewState();
}

class _GalleryViewState extends State<_GalleryView> {
  String? _category;
  final _captionCtrl = TextEditingController();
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

  Future<void> _upload(GalleryViewModel vm) async {
    final err = await vm.upload(
      category: _category,
      caption: _captionCtrl.text,
      images: _pickedImages,
    );
    if (!mounted) return;
    if (err == null) {
      widget.showToast("Images uploaded");
      setState(() {
        _category = null;
        _captionCtrl.clear();
        _pickedImages = [];
      });
    } else {
      widget.showToast(err, error: true);
    }
  }

  Future<void> _deleteItem(GalleryViewModel vm, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Delete this image?", style: AppTextStyles.h2),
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
    if (confirmed != true) return;

    final err = await vm.deleteItem(id);
    if (!mounted) return;
    if (err == null) {
      widget.showToast("Image deleted");
    } else {
      widget.showToast(err, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GalleryViewModel>(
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
            Text("Gallery", style: AppTextStyles.pageTitle),
            const SizedBox(height: 4),
            Text(
              "Photos shown to customers in the app",
              style: AppTextStyles.bodyMuted,
            ),
            const SizedBox(height: 18),

            //  upload panel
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
                  Text("Upload Images", style: AppTextStyles.title),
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
                          "Caption",
                          TextField(
                            controller: _captionCtrl,
                            style: AppTextStyles.body,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _labeled(
                    "Images (up to 20)",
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
                    width: 140,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: vm.submitting ? null : () => _upload(vm),
                      child: vm.submitting
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Text("Upload"),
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
                  Text("All Images", style: AppTextStyles.title),
                  const SizedBox(height: 14),
                  if (vm.items.isEmpty)
                    _EmptyRow(icon: Icons.image_outlined, text: "No images yet")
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
                              "Category",
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              "Caption",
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
                        rows: vm.items.asMap().entries.map<DataRow>((entry) {
                          final idx = entry.key;
                          final g = entry.value;
                          final urls = vm.items
                              .map<String>((e) => e["imageUrl"] as String)
                              .toList();
                          return DataRow(
                            cells: [
                              DataCell(
                                GestureDetector(
                                  onTap: () => FullscreenImageViewer.open(
                                    context,
                                    imageUrls: urls,
                                    initialIndex: idx,
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      g["imageUrl"],
                                      width: 42,
                                      height: 42,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  categoryLabel(g["category"], vm.categories),
                                  style: AppTextStyles.body,
                                ),
                              ),
                              DataCell(
                                Text(
                                  g["caption"] ?? "-",
                                  style: AppTextStyles.bodyMuted,
                                ),
                              ),
                              DataCell(
                                TextButton(
                                  onPressed: () => _deleteItem(vm, g["id"]),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.error,
                                  ),
                                  child: const Text("Delete"),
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
