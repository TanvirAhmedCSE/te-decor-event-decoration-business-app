import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
      child: const _GalleryView(),
    );
  }
}

class _GalleryView extends StatelessWidget {
  const _GalleryView();

  @override
  Widget build(BuildContext context) {
    return Consumer<GalleryViewModel>(
      builder: (ctx, vm, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(title: const Text("Gallery")),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //  Category filter
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _categoryChip(
                        label: "All",
                        selected: vm.selectedCategory == null,
                        onTap: () => vm.filterByCategory(null),
                      ),
                      ...vm.categories.map((c) {
                        final selected = vm.selectedCategory == c["value"];
                        return Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: _categoryChip(
                            label: c["label"]!,
                            selected: selected,
                            onTap: () => vm.filterByCategory(c["value"]),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                //  Loading / Error / Gallery
                if (vm.loading)
                  const Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  )
                else if (vm.error != null)
                  _ErrorState(message: vm.error!, onRetry: vm.load)
                else if (vm.gallery.isEmpty)
                  const _EmptyState()
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemCount: vm.gallery.length,
                    itemBuilder: (ctx, i) {
                      final item = vm.gallery[i];
                      final urls = vm.gallery
                          .map<String>((e) => e["imageUrl"] as String)
                          .toList();
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: GestureDetector(
                          onTap: () => FullscreenImageViewer.open(
                            context,
                            imageUrls: urls,
                            initialIndex: i,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              children: [
                                Expanded(
                                  child: Image.network(
                                    item["imageUrl"],
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    loadingBuilder: (ctx, child, progress) {
                                      if (progress == null) return child;
                                      return Container(
                                        color: AppColors.surfaceMuted,
                                      );
                                    },
                                    errorBuilder: (ctx, err, stack) =>
                                        Container(
                                          color: AppColors.surfaceMuted,
                                          child: const Icon(
                                            Icons.broken_image_outlined,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                  ),
                                ),
                                if (item["caption"] != null &&
                                    item["caption"].toString().isNotEmpty)
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(8),
                                    color: AppColors.surfaceMuted,
                                    child: Text(
                                      item["caption"],
                                      style: AppTextStyles.caption.copyWith(
                                        fontWeight: FontWeight.w400,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _categoryChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Center(
            child: Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: selected ? Colors.white : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.image_outlined,
            color: AppColors.textSecondary,
            size: 30,
          ),
          const SizedBox(height: 10),
          Text("No images found", style: AppTextStyles.bodyMuted),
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
        padding: const EdgeInsets.symmetric(vertical: 40),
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
