import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/analytics_viewmodel.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AnalyticsViewModel()..load(),
      child: const _AnalyticsView(),
    );
  }
}

class _AnalyticsView extends StatelessWidget {
  const _AnalyticsView();

  @override
  Widget build(BuildContext context) {
    return Consumer<AnalyticsViewModel>(
      builder: (ctx, vm, _) {
        if (vm.loading) {
          return const SizedBox(
            height: 400,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        if (vm.error != null) {
          return SizedBox(
            height: 400,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.error,
                    size: 32,
                  ),
                  const SizedBox(height: 10),
                  Text(vm.error!, style: AppTextStyles.bodyMuted),
                  const SizedBox(height: 14),
                  OutlinedButton(
                    onPressed: vm.load,
                    child: const Text("Retry"),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Analytics", style: AppTextStyles.pageTitle),
                IconButton(
                  onPressed: vm.load,
                  icon: const Icon(
                    Icons.refresh,
                    color: AppColors.textSecondary,
                  ),
                  tooltip: "Refresh",
                ),
              ],
            ),
            const SizedBox(height: 16),

            //  Revenue trend
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Revenue Trend", style: AppTextStyles.h2),
                      _RangeToggle(range: vm.range, onChanged: vm.setRange),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _BarChart(points: vm.currentSales),
                ],
              ),
            ),
            const SizedBox(height: 20),

            //  Status breakdowns
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Booking Status", style: AppTextStyles.h2),
                        const SizedBox(height: 16),
                        _StatusBar(
                          label: "Pending",
                          count: vm.pendingBookings,
                          total: vm.totalBookings,
                          color: AppColors.warning,
                        ),
                        _StatusBar(
                          label: "Confirmed",
                          count: vm.confirmedBookings,
                          total: vm.totalBookings,
                          color: AppColors.primary,
                        ),
                        _StatusBar(
                          label: "Completed",
                          count: vm.completedBookings,
                          total: vm.totalBookings,
                          color: AppColors.success,
                        ),
                        _StatusBar(
                          label: "Cancelled",
                          count: vm.cancelledBookings,
                          total: vm.totalBookings,
                          color: AppColors.error,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Custom Request Status",
                          style: AppTextStyles.h2,
                        ),
                        const SizedBox(height: 16),
                        _StatusBar(
                          label: "Pending",
                          count: vm.pendingRequests,
                          total: vm.totalRequests,
                          color: AppColors.warning,
                        ),
                        _StatusBar(
                          label: "Accepted",
                          count: vm.acceptedRequests,
                          total: vm.totalRequests,
                          color: AppColors.primary,
                        ),
                        _StatusBar(
                          label: "Completed",
                          count: vm.completedRequests,
                          total: vm.totalRequests,
                          color: AppColors.success,
                        ),
                        _StatusBar(
                          label: "Rejected / Cancelled",
                          count: vm.rejectedRequests + vm.cancelledRequests,
                          total: vm.totalRequests,
                          color: AppColors.error,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            //  Top packages + category breakdown
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Top Packages", style: AppTextStyles.h2),
                        const SizedBox(height: 14),
                        if (vm.topPackages.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              "No bookings yet",
                              style: AppTextStyles.bodyMuted,
                            ),
                          )
                        else
                          ...vm.topPackages.asMap().entries.map(
                            (e) => _RankRow(
                              rank: e.key + 1,
                              title: e.value.title,
                              subtitle: "${e.value.bookingCount} bookings",
                              trailing: _fmtMoney(e.value.revenue),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Revenue by Category",
                          style: AppTextStyles.h2,
                        ),
                        const SizedBox(height: 14),
                        if (vm.categoryBreakdown.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              "No revenue yet",
                              style: AppTextStyles.bodyMuted,
                            ),
                          )
                        else
                          ...(() {
                            final maxRevenue = vm.categoryBreakdown
                                .map((c) => c.revenue)
                                .fold<double>(0, (m, v) => v > m ? v : m);
                            return vm.categoryBreakdown.map(
                              (c) => _CategoryBar(
                                label: c.label,
                                revenue: c.revenue,
                                maxRevenue: maxRevenue,
                              ),
                            );
                          })(),
                      ],
                    ),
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

String _fmtCompact(double v) {
  if (v >= 100000) return '৳${(v / 100000).toStringAsFixed(1)}L';
  if (v >= 1000) return '৳${(v / 1000).toStringAsFixed(1)}k';
  return '৳${v.toStringAsFixed(0)}';
}

//  SHARED CARD SHELL
class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

//  RANGE TOGGLE (Daily / Weekly / Monthly)
class _RangeToggle extends StatelessWidget {
  final SalesRange range;
  final ValueChanged<SalesRange> onChanged;
  const _RangeToggle({required this.range, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget chip(String label, SalesRange r) {
      final active = range == r;
      return Padding(
        padding: const EdgeInsets.only(left: 6),
        child: Material(
          color: active ? AppColors.primary : AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => onChanged(r),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: active ? Colors.white : AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        chip("Daily", SalesRange.daily),
        chip("Weekly", SalesRange.weekly),
        chip("Monthly", SalesRange.monthly),
      ],
    );
  }
}

//  BAR CHART
class _BarChart extends StatelessWidget {
  final List<SalesPoint> points;
  const _BarChart({required this.points});

  @override
  Widget build(BuildContext context) {
    final maxAmount = points.fold<double>(
      0,
      (m, p) => p.amount > m ? p.amount : m,
    );

    return SizedBox(
      height: 190,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: points.map((p) {
          final factor = maxAmount == 0
              ? 0.0
              : (p.amount / maxAmount).clamp(0.0, 1.0);
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (p.amount > 0)
                    Text(
                      _fmtCompact(p.amount),
                      style: const TextStyle(
                        fontSize: 9,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Container(
                    height: 128 * factor + (p.amount > 0 ? 4 : 2),
                    decoration: BoxDecoration(
                      color: p.amount > 0
                          ? AppColors.accent
                          : AppColors.surfaceMuted,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    p.label,
                    style: AppTextStyles.caption,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

//  STATUS PROGRESS BAR
class _StatusBar extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;
  const _StatusBar({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : count / total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppTextStyles.body),
              Text("$count", style: AppTextStyles.title),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: AppColors.surfaceMuted,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

//  RANKED LIST ROW (top packages)
class _RankRow extends StatelessWidget {
  final int rank;
  final String title;
  final String subtitle;
  final String trailing;
  const _RankRow({
    required this.rank,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              "$rank",
              style: AppTextStyles.caption.copyWith(color: AppColors.primary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.title,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(subtitle, style: AppTextStyles.bodyMuted),
              ],
            ),
          ),
          Text(
            trailing,
            style: AppTextStyles.title.copyWith(color: AppColors.accent),
          ),
        ],
      ),
    );
  }
}

//  CATEGORY REVENUE BAR
class _CategoryBar extends StatelessWidget {
  final String label;
  final double revenue;
  final double maxRevenue;
  const _CategoryBar({
    required this.label,
    required this.revenue,
    required this.maxRevenue,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = maxRevenue == 0
        ? 0.0
        : (revenue / maxRevenue).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppTextStyles.body),
              Text(_fmtMoney(revenue), style: AppTextStyles.title),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: AppColors.surfaceMuted,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
