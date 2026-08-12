import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../packages/viewmodels/packages_viewmodel.dart';
import '../../packages/screens/package_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  final void Function(String msg, {bool error}) showToast;
  final VoidCallback onBackToHome;
  const FavoritesScreen({
    super.key,
    required this.showToast,
    required this.onBackToHome,
  });

  @override
  Widget build(BuildContext context) {
    return _FavoritesView(showToast: showToast, onBackToHome: onBackToHome);
  }
}

class _FavoritesView extends StatefulWidget {
  final void Function(String msg, {bool error}) showToast;
  final VoidCallback onBackToHome;
  const _FavoritesView({required this.showToast, required this.onBackToHome});

  @override
  State<_FavoritesView> createState() => _FavoritesViewState();
}

class _FavoritesViewState extends State<_FavoritesView> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PackagesViewModel>().loadIfNeeded();
      }
    });
  }

  String _fmtPicked(DateTime dt) {
    final date =
        "${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}";
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final ampm = dt.hour >= 12 ? "PM" : "AM";
    final minute = dt.minute.toString().padLeft(2, '0');
    return "$date $hour:$minute $ampm";
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PackagesViewModel>(
      builder: (ctx, vm, _) {
        final favorites = vm.packages
            .where((p) => vm.isFavorite(p["id"] as String))
            .toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text("Favorites"),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: widget.onBackToHome,
            ),
          ),
          body: (vm.loading || !vm.loaded) && vm.error == null
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : vm.error != null
              ? _ErrorState(message: vm.error!, onRetry: vm.load)
              : favorites.isEmpty
              ? const _EmptyState()
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: favorites.length,
                    itemBuilder: (ctx, i) => _packageCard(vm, favorites[i]),
                  ),
                ),
        );
      },
    );
  }

  Widget _packageCard(PackagesViewModel vm, dynamic p) {
    final images = (p["images"] as List?) ?? [];
    final id = p["id"] as String;
    final busy = vm.isFavoriteBusy(id);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (ctx) => PackageDetailScreen(
              package: p,
              viewModel: vm,
              showToast: widget.showToast,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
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
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (images.isNotEmpty)
              Stack(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 150,
                    child: Image.network(
                      images[0]["imageUrl"],
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => Container(
                        color: AppColors.surfaceMuted,
                        child: const Icon(
                          Icons.image_outlined,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: _heartButton(vm, id, busy),
                  ),
                ],
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: 12, right: 12),
                child: Align(
                  alignment: Alignment.topRight,
                  child: _heartButton(vm, id, busy),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p["title"] ?? "", style: AppTextStyles.title),
                  const SizedBox(height: 4),
                  Text(
                    p["description"] ?? "",
                    style: AppTextStyles.bodyMuted,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "৳${p["price"] ?? ""}",
                        style: AppTextStyles.title.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Row(
                        children: [
                          if (images.isEmpty) ...[
                            _heartButton(vm, id, busy, compact: true),
                            const SizedBox(width: 10),
                          ],
                          ElevatedButton(
                            onPressed: () => _showBookingForm(vm, p),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
                            ),
                            child: const Text("Book"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heartButton(
    PackagesViewModel vm,
    String id,
    bool busy, {
    bool compact = false,
  }) {
    return GestureDetector(
      onTap: busy
          ? null
          : () async {
              final msg = await vm.toggleFavorite(id);
              if (msg != null && mounted) {
                widget.showToast(msg, error: msg != "Removed from favorites");
              }
            },
      child: Container(
        width: compact ? 34 : 32,
        height: compact ? 34 : 32,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: compact ? Border.all(color: AppColors.border) : null,
          boxShadow: compact
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 6,
                  ),
                ],
        ),
        child: busy
            ? const Padding(
                padding: EdgeInsets.all(9),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              )
            : const Icon(Icons.favorite, color: AppColors.error, size: 18),
      ),
    );
  }

  void _showBookingForm(PackagesViewModel vm, Map packageData) {
    final venueCtrl = TextEditingController();
    final guestCountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final eventDateCtrl = TextEditingController();
    bool submitting = false;
    DateTime? selectedEventDateTime;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.of(ctx).viewInsets.bottom,
          ),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text("Book Package", style: AppTextStyles.h2),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          packageData["title"] ?? "",
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        "৳${packageData["price"]}",
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: eventDateCtrl,
                  readOnly: true,
                  style: AppTextStyles.body,
                  onTap: () async {
                    final date = await showDatePicker(
                      context: ctx,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date == null) return;
                    if (!ctx.mounted) return;

                    final time = await showTimePicker(
                      context: ctx,
                      initialTime: TimeOfDay.now(),
                    );
                    if (time == null) return;

                    final combined = DateTime(
                      date.year,
                      date.month,
                      date.day,
                      time.hour,
                      time.minute,
                    );
                    setModalState(() {
                      selectedEventDateTime = combined;
                      eventDateCtrl.text = _fmtPicked(combined);
                    });
                  },
                  decoration: const InputDecoration(
                    hintText: "Event Date & Time",
                    prefixIcon: Icon(
                      Icons.event_outlined,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: venueCtrl,
                  style: AppTextStyles.body,
                  decoration: const InputDecoration(
                    hintText: "Venue",
                    prefixIcon: Icon(
                      Icons.location_on_outlined,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: guestCountCtrl,
                  keyboardType: TextInputType.number,
                  style: AppTextStyles.body,
                  decoration: const InputDecoration(
                    hintText: "Guest Count",
                    prefixIcon: Icon(
                      Icons.groups_outlined,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  maxLines: 2,
                  style: AppTextStyles.body,
                  decoration: const InputDecoration(
                    hintText: "Special Note (optional)",
                    prefixIcon: Icon(
                      Icons.edit_note_outlined,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: submitting
                        ? null
                        : () async {
                            if (selectedEventDateTime == null ||
                                venueCtrl.text.isEmpty ||
                                guestCountCtrl.text.isEmpty) {
                              widget.showToast(
                                "Fill all required fields",
                                error: true,
                              );
                              return;
                            }
                            setModalState(() => submitting = true);
                            final err = await vm.createBooking(
                              packageId: packageData["id"],
                              eventDate: selectedEventDateTime!
                                  .toUtc()
                                  .toIso8601String(),
                              venue: venueCtrl.text,
                              guestCount: int.parse(guestCountCtrl.text),
                              note: noteCtrl.text.isEmpty
                                  ? null
                                  : noteCtrl.text,
                            );
                            setModalState(() => submitting = false);
                            if (err == null) {
                              Navigator.pop(ctx);
                              widget.showToast("Booking created successfully");
                            } else {
                              widget.showToast(err, error: true);
                            }
                          },
                    child: submitting
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Text("Confirm Booking"),
                  ),
                ),
              ],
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.favorite_border,
              color: AppColors.textSecondary,
              size: 30,
            ),
            const SizedBox(height: 10),
            Text(
              "No favorite packages yet.\nAdd some to your favorites!",
              style: AppTextStyles.bodyMuted,
              textAlign: TextAlign.center,
            ),
          ],
        ),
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
