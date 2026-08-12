import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/packages_viewmodel.dart';
import 'package_detail_screen.dart';

class PackagesScreen extends StatelessWidget {
  final void Function(String msg, {bool error}) showToast;
  const PackagesScreen({super.key, required this.showToast});

  @override
  Widget build(BuildContext context) {
    return _PackagesView(showToast: showToast);
  }
}

class _PackagesView extends StatefulWidget {
  final void Function(String msg, {bool error}) showToast;
  const _PackagesView({required this.showToast});

  @override
  State<_PackagesView> createState() => _PackagesViewState();
}

class _PackagesViewState extends State<_PackagesView> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PackagesViewModel>().loadIfNeeded();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PackagesViewModel>(
      builder: (ctx, vm, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(title: const Text("Packages")),
          body: (vm.loading || !vm.loaded) && vm.error == null
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : vm.error != null
              ? _ErrorState(message: vm.error!, onRetry: vm.load)
              : _buildBody(vm),
        );
      },
    );
  }

  Widget _buildBody(PackagesViewModel vm) {
    final filtered = vm.getFiltered(_searchCtrl.text);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //  Search
          TextField(
            controller: _searchCtrl,
            onChanged: (_) => setState(() {}),
            style: AppTextStyles.body,
            decoration: const InputDecoration(
              hintText: "Search packages...",
              prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: 14),

          //  Category filter
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _categoryChip(
                  label: "All",
                  selected:
                      vm.selectedCategory == null ||
                      vm.selectedCategory!.isEmpty,
                  onTap: () => vm.setCategory(null),
                ),
                ...vm.categories.map((c) {
                  final selected = vm.selectedCategory == c["value"];
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: _categoryChip(
                      label: c["label"]!,
                      selected: selected,
                      onTap: () => vm.setCategory(c["value"]),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 18),

          //  Results
          if (filtered.isEmpty)
            const _EmptyState()
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              itemBuilder: (ctx, i) => _packageItem(vm, filtered[i]),
            ),
        ],
      ),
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

  Widget _packageItem(PackagesViewModel vm, dynamic p) {
    final images = (p["images"] as List?) ?? [];
    final id = p["id"] as String;
    final isFav = vm.isFavorite(id);
    final favBusy = vm.isFavoriteBusy(id);

    return GestureDetector(
      // ============ TAP TO NAVIGATE TO DETAIL SCREEN ============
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
                    child: _heartButton(vm, id, isFav, favBusy),
                  ),
                ],
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: 12, right: 12),
                child: Align(
                  alignment: Alignment.topRight,
                  child: _heartButton(vm, id, isFav, favBusy),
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
                            _heartButton(vm, id, isFav, favBusy, compact: true),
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
    bool isFav,
    bool busy, {
    bool compact = false,
  }) {
    return GestureDetector(
      onTap: busy
          ? null
          : () async {
              final wasFav = isFav;
              final msg = await vm.toggleFavorite(id);
              if (msg != null && mounted) {
                widget.showToast(
                  msg,
                  error:
                      !wasFav &&
                      !vm.isFavorite(id) &&
                      msg != "Added to favorites",
                );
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
            : Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? AppColors.error : AppColors.textSecondary,
                size: 18,
              ),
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

    String fmtPicked(DateTime dt) {
      final date =
          "${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}";
      final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final ampm = dt.hour >= 12 ? "PM" : "AM";
      final minute = dt.minute.toString().padLeft(2, '0');
      return "$date $hour:$minute $ampm";
    }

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
                      eventDateCtrl.text = fmtPicked(combined);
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
            Icons.search_off,
            color: AppColors.textSecondary,
            size: 30,
          ),
          const SizedBox(height: 10),
          Text("No packages found", style: AppTextStyles.bodyMuted),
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
