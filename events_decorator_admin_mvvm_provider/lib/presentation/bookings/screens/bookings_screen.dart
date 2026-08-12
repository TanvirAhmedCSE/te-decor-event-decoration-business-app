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

  Future<void> _doAction(
    BuildContext context,
    BookingsViewModel vm,
    String id,
    String action,
  ) async {
    final err = await vm.doAction(id, action);
    if (err == null) {
      showToast("Booking ${action}ed");
    } else {
      showToast(err, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BookingsViewModel>(
      builder: (ctx, vm, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Bookings", style: AppTextStyles.pageTitle),
            const SizedBox(height: 4),
            Text(
              "Customer bookings for decor packages",
              style: AppTextStyles.bodyMuted,
            ),
            const SizedBox(height: 18),

            //  status filter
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

            if (vm.loading)
              const Padding(
                padding: EdgeInsets.only(top: 30),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              )
            else if (vm.error != null)
              Row(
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
              )
            else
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
                child: vm.bookings.isEmpty
                    ? _EmptyRow(
                        icon: Icons.calendar_today_outlined,
                        text: "No bookings found",
                      )
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(
                              label: Text(
                                "Customer",
                                style: TextStyle(color: Colors.black),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                "Package",
                                style: TextStyle(color: Colors.black),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                "Event Date",
                                style: TextStyle(color: Colors.black),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                "Venue",
                                style: TextStyle(color: Colors.black),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                "Guests",
                                style: TextStyle(color: Colors.black),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                "Status",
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
                          rows: vm.bookings.map<DataRow>((b) {
                            final id = b["id"];
                            final busy = vm.isBusy(id);
                            final status = b["status"] ?? "";
                            final user = b["user"];
                            final pkg = b["package"];
                            return DataRow(
                              cells: [
                                DataCell(
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        user?["name"] ?? "-",
                                        style: AppTextStyles.body.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (user?["phone"] != null &&
                                          user["phone"].toString().isNotEmpty)
                                        Text(
                                          user["phone"],
                                          style: AppTextStyles.caption.copyWith(
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    pkg?["title"] ?? "-",
                                    style: AppTextStyles.body,
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    fmtDate(b["eventDate"]),
                                    style: AppTextStyles.body,
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    b["venue"] ?? "",
                                    style: AppTextStyles.body,
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    "${b["guestCount"] ?? ""}",
                                    style: AppTextStyles.body,
                                  ),
                                ),
                                DataCell(_statusBadge(status)),
                                DataCell(
                                  busy
                                      ? const SizedBox(
                                          height: 18,
                                          width: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.primary,
                                          ),
                                        )
                                      : Row(
                                          children: [
                                            if (status == "pending")
                                              TextButton(
                                                onPressed: () => _doAction(
                                                  context,
                                                  vm,
                                                  id,
                                                  "confirm",
                                                ),
                                                style: TextButton.styleFrom(
                                                  foregroundColor:
                                                      AppColors.success,
                                                ),
                                                child: const Text("Confirm"),
                                              ),
                                            if (status == "confirmed")
                                              TextButton(
                                                onPressed: () => _doAction(
                                                  context,
                                                  vm,
                                                  id,
                                                  "complete",
                                                ),
                                                style: TextButton.styleFrom(
                                                  foregroundColor:
                                                      AppColors.success,
                                                ),
                                                child: const Text("Complete"),
                                              ),
                                            if (status != "cancelled" &&
                                                status != "completed")
                                              TextButton(
                                                onPressed: () => _doAction(
                                                  context,
                                                  vm,
                                                  id,
                                                  "cancel",
                                                ),
                                                style: TextButton.styleFrom(
                                                  foregroundColor:
                                                      AppColors.error,
                                                ),
                                                child: const Text("Cancel"),
                                              ),
                                          ],
                                        ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
              ),
          ],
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
