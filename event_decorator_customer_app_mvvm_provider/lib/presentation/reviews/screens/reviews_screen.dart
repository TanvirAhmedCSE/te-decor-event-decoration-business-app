import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/reviews_viewmodel.dart';
import '../../../core/network/api_service.dart';

class ReviewsScreen extends StatelessWidget {
  final void Function(String msg, {bool error}) showToast;
  final VoidCallback onBackToHome;
  const ReviewsScreen({
    super.key,
    required this.showToast,
    required this.onBackToHome,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ReviewsViewModel()..loadPackages(),
      child: _ReviewsView(showToast: showToast, onBackToHome: onBackToHome),
    );
  }
}

class _ReviewsView extends StatelessWidget {
  final void Function(String msg, {bool error}) showToast;
  final VoidCallback onBackToHome;
  const _ReviewsView({required this.showToast, required this.onBackToHome});

  String _renderStars(int rating) {
    return "★" * rating + "☆" * (5 - rating);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReviewsViewModel>(
      builder: (ctx, vm, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text("Reviews & Ratings"),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: onBackToHome,
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //  Package selector
                if (vm.packages.isNotEmpty) ...[
                  Text("Select Package", style: AppTextStyles.caption),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: vm.selectedPackageId,
                        isExpanded: true,
                        style: AppTextStyles.body,
                        dropdownColor: AppColors.surface,
                        icon: const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColors.textSecondary,
                        ),
                        items: vm.packages
                            .map<DropdownMenuItem<String>>(
                              (p) => DropdownMenuItem<String>(
                                value: p["id"] as String,
                                child: Text(p["title"] ?? ""),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) vm.loadReviews(v);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                //  Add review button
                if (vm.selectedPackageId != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          _showReviewForm(context, vm, vm.selectedPackageId!),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text("Add Review "),
                    ),
                  ),

                const SizedBox(height: 16),

                //  Loading / Error / Reviews
                if (vm.loading)
                  const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  )
                else if (vm.error != null)
                  _ErrorState(
                    message: vm.error!,
                    onRetry: () => vm.loadReviews(vm.selectedPackageId!),
                  )
                else if (vm.reviews.isEmpty)
                  const _EmptyState()
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: vm.reviews.length,
                    itemBuilder: (ctx, i) => _reviewCard(vm.reviews[i]),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _reviewCard(dynamic review) {
    final user = review["user"];
    final rating = (review["rating"] ?? 0) as int;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user?["name"] ?? "-", style: AppTextStyles.title),
                    const SizedBox(height: 2),
                    Text(
                      fmtDate(review["createdAt"]),
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                _renderStars(rating),
                style: const TextStyle(fontSize: 15, color: AppColors.accent),
              ),
            ],
          ),
          if (review["comment"] != null &&
              review["comment"].toString().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(review["comment"], style: AppTextStyles.body),
          ],
        ],
      ),
    );
  }

  void _showReviewForm(
    BuildContext context,
    ReviewsViewModel vm,
    String packageId,
  ) {
    int rating = 5;
    final commentCtrl = TextEditingController();
    bool submitting = false;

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
                Text("Write a Review", style: AppTextStyles.h2),
                const SizedBox(height: 16),
                Text("Rating", style: AppTextStyles.caption),
                const SizedBox(height: 8),
                Row(
                  children: List.generate(5, (i) {
                    return GestureDetector(
                      onTap: () => setModalState(() => rating = i + 1),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Text(
                          i < rating ? "★" : "☆",
                          style: TextStyle(
                            fontSize: 30,
                            color: i < rating
                                ? AppColors.accent
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                Text("Comment (optional)", style: AppTextStyles.caption),
                const SizedBox(height: 8),
                TextField(
                  controller: commentCtrl,
                  maxLines: 3,
                  style: AppTextStyles.body,
                  decoration: const InputDecoration(
                    hintText: "Share your experience...",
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
                            setModalState(() => submitting = true);
                            final err = await vm.submitReview(
                              packageId: packageId,
                              rating: rating,
                              comment: commentCtrl.text.isEmpty
                                  ? null
                                  : commentCtrl.text,
                            );
                            if (!ctx.mounted) return;
                            setModalState(() => submitting = false);
                            if (err == null) {
                              Navigator.pop(ctx);
                              showToast("Review submitted successfully");
                            } else {
                              showToast(err, error: true);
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
                        : const Text("Submit Review"),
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
            Icons.star_border,
            color: AppColors.textSecondary,
            size: 30,
          ),
          const SizedBox(height: 10),
          Text("No reviews yet", style: AppTextStyles.bodyMuted),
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
