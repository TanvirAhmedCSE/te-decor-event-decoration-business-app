import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/network/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/bookings_viewmodel.dart';

class BookingsScreen extends StatelessWidget {
  final void Function(String msg, {bool error}) showToast;
  const BookingsScreen({super.key, required this.showToast});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BookingsViewModel()..load(),
      child: _BookingsView(showToast: showToast),
    );
  }
}

class _BookingsView extends StatelessWidget {
  final void Function(String msg, {bool error}) showToast;
  const _BookingsView({required this.showToast});

  Color _statusColor(String status) {
    switch (status) {
      case "pending":
        return AppColors.warning;
      case "confirmed":
        return AppColors.primary;
      case "completed":
        return AppColors.success;
      case "cancelled":
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  Widget _statusBadge(String status) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.isEmpty ? "-" : status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Future<void> _cancel(
    BuildContext context,
    BookingsViewModel vm,
    String id,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Cancel booking?", style: AppTextStyles.h2),
        content: Text(
          "This can't be undone. Are you sure you want to cancel this booking?",
          style: AppTextStyles.bodyMuted,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Keep it"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text("Cancel booking"),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final err = await vm.cancelBooking(id);
    if (err == null) {
      showToast("Booking cancelled");
    } else {
      showToast(err, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BookingsViewModel>(
      builder: (ctx, vm, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(title: const Text("My Bookings")),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //  Status filter
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: kBookingStatuses.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (ctx, i) {
                      final s = kBookingStatuses[i];
                      final selected = vm.statusFilter == s;
                      return _statusChip(
                        label: s.isEmpty ? "All" : s,
                        selected: selected,
                        onTap: () => vm.setStatusFilter(s),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),

                //  Loading / Error / List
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
                else if (vm.bookings.isEmpty)
                  const _EmptyState()
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: vm.bookings.length,
                    itemBuilder: (ctx, i) =>
                        _bookingCard(context, vm, vm.bookings[i]),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statusChip({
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

  Widget _bookingCard(
    BuildContext context,
    BookingsViewModel vm,
    dynamic booking,
  ) {
    final pkg = booking["package"];
    final images = (pkg?["images"] as List?) ?? [];
    final status = booking["status"] ?? "";
    final id = booking["id"];
    final busy = vm.isCancelling(id);

    return Container(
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
            SizedBox(
              width: double.infinity,
              height: 120,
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
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        pkg?["title"] ?? "-",
                        style: AppTextStyles.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _statusBadge(status),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Event Date", style: AppTextStyles.caption),
                        const SizedBox(height: 2),
                        Text(
                          fmtDateOnly(booking["eventDate"]),
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text("Price", style: AppTextStyles.caption),
                        const SizedBox(height: 2),
                        Text(
                          "৳${pkg?["price"] ?? ""}",
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _infoLine(
                  Icons.location_on_outlined,
                  "Venue: ${booking["venue"] ?? "-"}",
                ),
                const SizedBox(height: 2),
                _infoLine(
                  Icons.groups_outlined,
                  "Guests: ${booking["guestCount"] ?? "-"}",
                ),
                if (booking["note"] != null &&
                    booking["note"].toString().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  _infoLine(
                    Icons.edit_note_outlined,
                    "Note: ${booking["note"]}",
                    maxLines: 2,
                  ),
                ],
                if (status == "pending") ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton(
                      onPressed: busy ? null : () => _cancel(context, vm, id),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                      ),
                      child: busy
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.error,
                              ),
                            )
                          : const Text("Cancel Booking"),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoLine(IconData icon, String text, {int maxLines = 1}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMuted,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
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
            Icons.calendar_today_outlined,
            color: AppColors.textSecondary,
            size: 30,
          ),
          const SizedBox(height: 10),
          Text("No bookings found", style: AppTextStyles.bodyMuted),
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
