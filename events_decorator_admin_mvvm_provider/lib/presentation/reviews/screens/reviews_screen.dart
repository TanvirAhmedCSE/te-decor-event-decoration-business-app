import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/network/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/reviews_viewmodel.dart';

class ReviewsScreen extends StatelessWidget {
  final void Function(String msg, {bool error}) showToast;
  const ReviewsScreen({super.key, required this.showToast});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ReviewsViewModel()..load(),
      child: _ReviewsView(showToast: showToast),
    );
  }
}

class _ReviewsView extends StatelessWidget {
  final void Function(String msg, {bool error}) showToast;
  const _ReviewsView({required this.showToast});

  String _stars(int rating) {
    return "★" * rating + "☆" * (5 - rating);
  }

  Future<void> _deleteReview(
    BuildContext context,
    ReviewsViewModel vm,
    String id,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Delete this review?", style: AppTextStyles.h2),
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

    final err = await vm.deleteReview(id);
    if (err == null) {
      showToast("Review deleted");
    } else {
      showToast(err, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReviewsViewModel>(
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
            Text("Reviews", style: AppTextStyles.pageTitle),
            const SizedBox(height: 4),
            Text(
              "Customer reviews left on completed bookings",
              style: AppTextStyles.bodyMuted,
            ),
            const SizedBox(height: 18),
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
              child: vm.reviews.isEmpty
                  ? _EmptyRow(icon: Icons.star_outline, text: "No reviews yet")
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(
                            label: Text(
                              "User",
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              "Rating",
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              "Comment",
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              "Date",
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
                        rows: vm.reviews.map<DataRow>((r) {
                          final user = r["user"];
                          final rating = (r["rating"] ?? 0) as int;
                          return DataRow(
                            cells: [
                              DataCell(
                                Text(
                                  user?["name"] ?? "-",
                                  style: AppTextStyles.body.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              DataCell(
                                SizedBox(
                                  width: 100,
                                  child: Text(
                                    _stars(rating),
                                    softWrap: false,
                                    overflow: TextOverflow.visible,
                                    style: const TextStyle(
                                      color: AppColors.accent,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(
                                SizedBox(
                                  width: 220,
                                  child: Text(
                                    r["comment"] ?? "-",
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                    style: AppTextStyles.bodyMuted,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  fmtDate(r["createdAt"]),
                                  style: AppTextStyles.body,
                                ),
                              ),
                              DataCell(
                                TextButton(
                                  onPressed: () =>
                                      _deleteReview(context, vm, r["id"]),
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
            ),
          ],
        );
      },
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
