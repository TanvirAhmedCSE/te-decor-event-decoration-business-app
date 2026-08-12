import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/packages_viewmodel.dart';

class PackageDetailScreen extends StatefulWidget {
  final Map<String, dynamic> package;
  final PackagesViewModel viewModel;
  final void Function(String msg, {bool error}) showToast;

  const PackageDetailScreen({
    super.key,
    required this.package,
    required this.viewModel,
    required this.showToast,
  });

  @override
  State<PackageDetailScreen> createState() => _PackageDetailScreenState();
}

class _PackageDetailScreenState extends State<PackageDetailScreen> {
  late PageController _imageController;
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _imageController = PageController();
  }

  @override
  void dispose() {
    _imageController.dispose();
    super.dispose();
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
    final images = (widget.package["images"] as List?) ?? [];
    final id = widget.package["id"] as String;
    final isFav = widget.viewModel.isFavorite(id);
    final favBusy = widget.viewModel.isFavoriteBusy(id);

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context);
        return false;
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text("Package Details"),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(child: _heartButton(isFav, favBusy, id)),
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //  IMAGE CAROUSEL
              if (images.isNotEmpty)
                _buildImageCarousel(images)
              else
                _buildNoImagePlaceholder(),

              //  CONTENT SECTION
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title & Price Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.package["title"] ?? "",
                                style: AppTextStyles.h1,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "৳${widget.package["price"] ?? ""}",
                                style: AppTextStyles.h2.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Category Badge
                    if (widget.package["category"] != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.package["category"],
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),

                    // Divider
                    const Divider(color: AppColors.border, height: 1),
                    const SizedBox(height: 20),

                    // Description
                    Text("About", style: AppTextStyles.h2),
                    const SizedBox(height: 8),
                    Text(
                      widget.package["description"] ??
                          "No description available",
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.6,
                      ),
                    ),

                    // Features (if available)
                    if (widget.package["features"] != null &&
                        (widget.package["features"] as List?)?.isNotEmpty ==
                            true) ...[
                      const SizedBox(height: 24),
                      const Divider(color: AppColors.border, height: 1),
                      const SizedBox(height: 20),
                      Text("Features", style: AppTextStyles.h2),
                      const SizedBox(height: 12),
                      ...(widget.package["features"] as List).map<Widget>(
                        (feature) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: AppColors.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  feature.toString(),
                                  style: AppTextStyles.body,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
        //  BOTTOM ACTION BAR
        bottomNavigationBar: Container(
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            14 + MediaQuery.of(context).padding.bottom,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: () => _showBookingForm(),
              child: const Text("Book This Package"),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageCarousel(List images) {
    return Column(
      children: [
        // Image PageView
        SizedBox(
          height: 280,
          child: PageView.builder(
            controller: _imageController,
            onPageChanged: (index) {
              setState(() => _currentImageIndex = index);
            },
            itemCount: images.length,
            itemBuilder: (ctx, i) => Container(
              color: AppColors.surfaceMuted,
              child: Image.network(
                images[i]["imageUrl"] ?? "",
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, stack) => Container(
                  color: AppColors.surfaceMuted,
                  child: const Icon(
                    Icons.image_outlined,
                    color: AppColors.textSecondary,
                    size: 40,
                  ),
                ),
              ),
            ),
          ),
        ),
        // Carousel Dots
        if (images.length > 1)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                images.length,
                (i) => Container(
                  width: i == _currentImageIndex ? 24 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: i == _currentImageIndex
                        ? AppColors.primary
                        : AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          )
        else
          const SizedBox(height: 14),
      ],
    );
  }

  Widget _buildNoImagePlaceholder() {
    return Container(
      height: 280,
      width: double.infinity,
      color: AppColors.surfaceMuted,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_outlined, size: 48, color: AppColors.textSecondary),
          const SizedBox(height: 12),
          Text("No images available", style: AppTextStyles.bodyMuted),
        ],
      ),
    );
  }

  Widget _heartButton(bool isFav, bool busy, String id) {
    return GestureDetector(
      onTap: busy
          ? null
          : () async {
              final msg = await widget.viewModel.toggleFavorite(id);
              if (msg != null && mounted) {
                setState(() {}); // Rebuild to update favorite state
                widget.showToast(msg);
              }
            },
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: busy
            ? const Padding(
                padding: EdgeInsets.all(10),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              )
            : Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? AppColors.error : AppColors.textSecondary,
                size: 20,
              ),
      ),
    );
  }

  void _showBookingForm() {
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
                          widget.package["title"] ?? "",
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        "৳${widget.package["price"]}",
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
                            final err = await widget.viewModel.createBooking(
                              packageId: widget.package["id"],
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
                              Navigator.pop(context); // Close detail screen too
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
