import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/dashboard_viewmodel.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DashboardViewModel()..load(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardViewModel>(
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
            Text("Dashboard", style: AppTextStyles.pageTitle),
            const SizedBox(height: 4),
            Text(
              "A quick look at how the business is doing",
              style: AppTextStyles.bodyMuted,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _KpiCard(
                    label: "Total Revenue",
                    value: _fmtMoney(vm.totalRevenue),
                    icon: Icons.payments_outlined,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _KpiCard(
                    label: "Total Bookings",
                    value: "${vm.totalBookings}",
                    icon: Icons.calendar_today_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _KpiCard(
                    label: "Pending Bookings",
                    value: "${vm.pendingBookings}",
                    icon: Icons.hourglass_empty,
                    color: AppColors.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _KpiCard(
                    label: "Custom Requests",
                    value: "${vm.totalRequests}",
                    icon: Icons.request_quote_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _KpiCard(
                    label: "Average Rating",
                    value: vm.totalReviews == 0
                        ? "—"
                        : vm.averageRating.toStringAsFixed(1),
                    icon: Icons.star_outline,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _KpiCard(
                    label: "Total Reviews",
                    value: "${vm.totalReviews}",
                    icon: Icons.reviews_outlined,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

//  MONEY FORMAT (Taka, comma-grouped)
String _fmtMoney(double v) {
  final rounded = v.round();
  final digits = rounded.abs().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final posFromEnd = digits.length - i;
    buffer.write(digits[i]);
    if (posFromEnd > 1 && (posFromEnd - 1) % 3 == 0) buffer.write(',');
  }
  return '${rounded < 0 ? '-' : ''}৳$buffer';
}

//  KPI CARD
class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 16),
          Text(value, style: AppTextStyles.h1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(label, style: AppTextStyles.bodyMuted),
        ],
      ),
    );
  }
}
