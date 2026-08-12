import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/network/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/custom_requests_viewmodel.dart';
import '../../common/widgets/fullscreen_image_viewer.dart';

class CustomRequestsScreen extends StatelessWidget {
  final void Function(String msg, {bool error}) showToast;
  const CustomRequestsScreen({super.key, required this.showToast});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CustomRequestsViewModel()..load(),
      child: _CustomRequestsView(showToast: showToast),
    );
  }
}

class _CustomRequestsView extends StatelessWidget {
  final void Function(String msg, {bool error}) showToast;
  const _CustomRequestsView({required this.showToast});

  Color _statusColor(String status) {
    switch (status) {
      case "pending":
        return AppColors.warning;
      case "accepted":
        return AppColors.primary;
      case "completed":
        return AppColors.success;
      case "rejected":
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
    CustomRequestsViewModel vm,
    String id,
    String action,
  ) async {
    final err = await vm.doAction(id, action);
    if (err == null) {
      showToast("Request ${action}ed");
    } else {
      showToast(err, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CustomRequestsViewModel>(
      builder: (ctx, vm, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Custom Requests", style: AppTextStyles.pageTitle),
            const SizedBox(height: 4),
            Text(
              "Custom event requests submitted by customers",
              style: AppTextStyles.bodyMuted,
            ),
            const SizedBox(height: 18),

            //  status filter
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: kRequestStatuses.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (ctx, i) {
                  final s = kRequestStatuses[i];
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
                child: vm.requests.isEmpty
                    ? _EmptyRow(
                        icon: Icons.request_quote_outlined,
                        text: "No custom requests found",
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
                                "Event Type",
                                style: TextStyle(color: Colors.black),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                "Budget",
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
                                "Description",
                                style: TextStyle(color: Colors.black),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                "Images",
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
                          rows: vm.requests.map<DataRow>((r) {
                            final id = r["id"];
                            final busy = vm.isBusy(id);
                            final status = r["status"] ?? "";
                            final user = r["user"];
                            final images = (r["images"] as List?) ?? [];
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
                                    r["eventType"] ?? "",
                                    style: AppTextStyles.body,
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    "${r["budget"] ?? "-"}",
                                    style: AppTextStyles.body,
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    fmtDate(r["eventDate"]),
                                    style: AppTextStyles.body,
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    r["venue"] ?? "",
                                    style: AppTextStyles.body,
                                  ),
                                ),
                                DataCell(
                                  SizedBox(
                                    width: 160,
                                    child: Text(
                                      r["description"] ?? "-",
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: AppTextStyles.bodyMuted,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  SizedBox(
                                    width: 120,
                                    child: Wrap(
                                      spacing: 4,
                                      runSpacing: 4,
                                      children: images
                                          .asMap()
                                          .entries
                                          .map<Widget>((entry) {
                                            final idx = entry.key;
                                            final img = entry.value;
                                            final urls = images
                                                .map<String>(
                                                  (e) =>
                                                      e["imageUrl"] as String,
                                                )
                                                .toList();
                                            return GestureDetector(
                                              onTap: () =>
                                                  FullscreenImageViewer.open(
                                                    context,
                                                    imageUrls: urls,
                                                    initialIndex: idx,
                                                  ),
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                child: Image.network(
                                                  img["imageUrl"],
                                                  width: 36,
                                                  height: 36,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            );
                                          })
                                          .toList(),
                                    ),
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
                                            if (status == "pending") ...[
                                              TextButton(
                                                onPressed: () =>
                                                    _doAction(vm, id, "accept"),
                                                style: TextButton.styleFrom(
                                                  foregroundColor:
                                                      AppColors.success,
                                                ),
                                                child: const Text("Accept"),
                                              ),
                                              TextButton(
                                                onPressed: () =>
                                                    _doAction(vm, id, "reject"),
                                                style: TextButton.styleFrom(
                                                  foregroundColor:
                                                      AppColors.error,
                                                ),
                                                child: const Text("Reject"),
                                              ),
                                            ],
                                            if (status == "accepted") ...[
                                              TextButton(
                                                onPressed: () => _doAction(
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
                                              TextButton(
                                                onPressed: () =>
                                                    _doAction(vm, id, "cancel"),
                                                style: TextButton.styleFrom(
                                                  foregroundColor:
                                                      AppColors.error,
                                                ),
                                                child: const Text("Cancel"),
                                              ),
                                            ],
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
