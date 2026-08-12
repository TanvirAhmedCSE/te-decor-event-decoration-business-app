import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/home_viewmodel.dart';
import '../widgets/services_wheel.dart';
import '../../common/widgets/fullscreen_image_viewer.dart';
import '../../packages/viewmodels/packages_viewmodel.dart';
import '../../packages/screens/package_detail_screen.dart';
import '../../app_shell/viewmodels/app_shell_viewmodel.dart';
import '../../gallery/screens/gallery_screen.dart';

class HomeScreen extends StatelessWidget {
  final void Function(String msg, {bool error}) showToast;
  final GlobalKey<ScaffoldState> scaffoldKey;

  const HomeScreen({
    super.key,
    required this.showToast,
    required this.scaffoldKey,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeViewModel()..load(),
      child: _HomeView(scaffoldKey: scaffoldKey, showToast: showToast),
    );
  }
}

class _HomeView extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  final void Function(String msg, {bool error}) showToast;
  const _HomeView({required this.scaffoldKey, required this.showToast});

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeViewModel>(
      builder: (ctx, vm, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text("Home"),
            titleSpacing: 5,
            leading: IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => scaffoldKey.currentState?.openDrawer(),
            ),
          ),
          body: vm.loading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : vm.error != null
              ? _ErrorState(message: vm.error!, onRetry: vm.load)
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: vm.load,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (vm.company != null) ...[
                          _companyCard(vm.company!),
                          const SizedBox(height: 24),
                        ],

                        _sectionTitle(
                          "Featured Packages",
                          onSeeAll: () => _goToPackagesTab(context),
                        ),
                        const SizedBox(height: 12),
                        if (vm.featured.isEmpty)
                          const _EmptyRow(
                            icon: Icons.shopping_bag_outlined,
                            text: "No featured packages yet",
                          )
                        else
                          SizedBox(
                            height: 190,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: vm.featured.length,
                              itemBuilder: (ctx, i) => GestureDetector(
                                onTap: () =>
                                    _openPackageDetail(ctx, vm.featured[i]),
                                child: _packageCard(vm.featured[i]),
                              ),
                            ),
                          ),
                        const SizedBox(height: 24),

                        _sectionTitle(
                          "Latest Gallery",
                          onSeeAll: () => _openGalleryScreen(context),
                        ),
                        const SizedBox(height: 12),
                        if (vm.gallery.isEmpty)
                          const _EmptyRow(
                            icon: Icons.image_outlined,
                            text: "No gallery images yet",
                          )
                        else
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 1,
                                ),
                            itemCount: vm.gallery.length,
                            itemBuilder: (ctx, i) {
                              final g = vm.gallery[i];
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
                                  child: Image.network(
                                    g["imageUrl"],
                                    fit: BoxFit.cover,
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
                              );
                            },
                          ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }

  void _goToPackagesTab(BuildContext context) {
    context.read<AppShellViewModel>().navigateTo(1);
  }

  void _openGalleryScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GalleryScreen(showToast: showToast)),
    );
  }

  Future<void> _openPackageDetail(BuildContext context, dynamic package) async {
    final packagesVm = context.read<PackagesViewModel>();

    if (!packagesVm.loaded) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
      await packagesVm.loadIfNeeded();
      if (context.mounted) Navigator.pop(context); // close loader
    }

    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PackageDetailScreen(
          package: package,
          viewModel: packagesVm,
          showToast: showToast,
        ),
      ),
    );
  }

  Widget _sectionTitle(String text, {VoidCallback? onSeeAll}) {
    if (onSeeAll == null) {
      return Text(text, style: AppTextStyles.h2);
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(text, style: AppTextStyles.h2),
        TextButton(
          onPressed: onSeeAll,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            minimumSize: const Size(0, 0),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            "See All",
            style: AppTextStyles.body.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _companyCard(Map<String, dynamic> company) {
    final services = ((company["services"] as List?) ?? [])
        .map((s) => s.toString())
        .toList();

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
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (company["logoUrl"] != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      company["logoUrl"],
                      height: 56,
                      fit: BoxFit.cover,
                    ),
                  ),
                const SizedBox(height: 10),
                Text(company["name"] ?? "", style: AppTextStyles.title),
                if ((company["about"] as String?)?.isNotEmpty == true) ...[
                  const SizedBox(height: 4),
                  Text(
                    company["about"],
                    style: AppTextStyles.bodyMuted,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 10),
                if (company["phone"] != null)
                  _contactRow(Icons.call_outlined, company["phone"]),
                if (company["address"] != null) ...[
                  const SizedBox(height: 4),
                  _contactRow(Icons.location_on_outlined, company["address"]),
                ],
              ],
            ),
          ),
          if (services.isNotEmpty) ...[
            const SizedBox(width: 12),
            Expanded(flex: 3, child: ServicesWheel(services: services)),
          ],
        ],
      ),
    );
  }

  Widget _contactRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _packageCard(dynamic p) {
    final images = (p["images"] as List?) ?? [];
    return Container(
      width: 155,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),

      child: Stack(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 100,
                  child: images.isNotEmpty
                      ? Image.network(images[0]["imageUrl"], fit: BoxFit.cover)
                      : Container(
                          color: AppColors.surfaceMuted,
                          child: const Icon(
                            Icons.image_outlined,
                            color: AppColors.textSecondary,
                          ),
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p["title"] ?? "",
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "৳${p["price"] ?? ""}",
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          Positioned(
            top: 8,
            right: 8,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.76),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: const Icon(
                Icons.info_outline,
                size: 16,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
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
      padding: const EdgeInsets.symmetric(vertical: 22),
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
