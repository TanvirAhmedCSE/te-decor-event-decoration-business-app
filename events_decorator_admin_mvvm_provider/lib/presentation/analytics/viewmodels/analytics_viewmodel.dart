import 'package:flutter/foundation.dart';
import '../../../core/network/api_service.dart';
import '../../../data/repositories/analytics_repository.dart';

enum SalesRange { daily, weekly, monthly }

class SalesPoint {
  final DateTime bucketStart;
  final String label;
  final double amount;
  SalesPoint({
    required this.bucketStart,
    required this.label,
    required this.amount,
  });
}

class _RevenueEvent {
  final String? category;
  final double amount;
  final DateTime date;
  _RevenueEvent({
    required this.category,
    required this.amount,
    required this.date,
  });
}

class PackageStat {
  final String id;
  final String title;
  final String? category;
  final int bookingCount;
  final double revenue;
  PackageStat({
    required this.id,
    required this.title,
    required this.category,
    required this.bookingCount,
    required this.revenue,
  });
}

class CategoryStat {
  final String category;
  final String label;
  final int bookingCount;
  final double revenue;
  CategoryStat({
    required this.category,
    required this.label,
    required this.bookingCount,
    required this.revenue,
  });
}

class AnalyticsViewModel extends ChangeNotifier {
  final AnalyticsRepository _repo = AnalyticsRepository();

  bool loading = true;
  String? error;

  List _bookings = [];
  List _customRequests = [];
  List _packages = [];
  List<Map<String, String>> _categories = [];

  SalesRange range = SalesRange.daily;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final data = await _repo.fetchRawData();
      _bookings = data.bookings;
      _customRequests = data.customRequests;
      _packages = data.packages;
      _categories = data.categories;
    } catch (e) {
      error = e is ApiException ? e.message : "Failed to load analytics";
    }
    loading = false;
    notifyListeners();
  }

  void setRange(SalesRange r) {
    if (range == r) return;
    range = r;
    notifyListeners();
  }

  //  HELPERS
  DateTime _parse(String? s) =>
      s != null ? DateTime.parse(s).toLocal() : DateTime.now();

  bool _isRevenueStatus(String? status) =>
      status == "confirmed" || status == "completed";

  double _priceOf(dynamic booking) {
    final pkg = booking["package"];
    if (pkg == null) return 0.0;
    final p = pkg["price"];
    if (p is num) return p.toDouble();
    return double.tryParse(p.toString()) ?? 0.0;
  }

  double _budgetOf(dynamic request) {
    final b = request["budget"];
    if (b == null) return 0.0;
    if (b is num) return b.toDouble();
    return double.tryParse(b.toString()) ?? 0.0;
  }

  int _countStatus(List list, String status) =>
      list.where((x) => x["status"] == status).length;

  List<_RevenueEvent> get _revenueEvents {
    final events = <_RevenueEvent>[];
    for (final b in _bookings) {
      if (!_isRevenueStatus(b["status"] as String?)) continue;
      final pkg = b["package"];
      events.add(
        _RevenueEvent(
          category: pkg?["category"] as String?,
          amount: _priceOf(b),
          date: _parse(b["createdAt"] as String?),
        ),
      );
    }
    for (final r in _customRequests) {
      if (r["status"] != "completed") continue;
      events.add(
        _RevenueEvent(
          category: r["eventType"] as String?,
          amount: _budgetOf(r),
          date: _parse(r["createdAt"] as String?),
        ),
      );
    }
    return events;
  }

  //  KPIs
  int get totalBookings => _bookings.length;
  int get pendingBookings => _countStatus(_bookings, "pending");
  int get confirmedBookings => _countStatus(_bookings, "confirmed");
  int get completedBookings => _countStatus(_bookings, "completed");
  int get cancelledBookings => _countStatus(_bookings, "cancelled");

  int get totalRequests => _customRequests.length;
  int get pendingRequests => _countStatus(_customRequests, "pending");
  int get acceptedRequests => _countStatus(_customRequests, "accepted");
  int get completedRequests => _countStatus(_customRequests, "completed");
  int get rejectedRequests => _countStatus(_customRequests, "rejected");
  int get cancelledRequests => _countStatus(_customRequests, "cancelled");

  //  SALES TREND
  DateTime _startOfWeek(DateTime d) {
    final date = DateTime(d.year, d.month, d.day);
    return date.subtract(Duration(days: date.weekday - 1)); // Monday start
  }

  List<SalesPoint> _bucketed({
    required int count,
    required Duration step,
    required DateTime Function(DateTime) keyFor,
    required String Function(DateTime) labelFor,
  }) {
    final todayKey = keyFor(DateTime.now());
    final totalsByKey = <DateTime, double>{};
    for (final e in _revenueEvents) {
      final key = keyFor(e.date);
      totalsByKey[key] = (totalsByKey[key] ?? 0) + e.amount;
    }
    return [
      for (int i = count - 1; i >= 0; i--)
        () {
          final bucketDate = todayKey.subtract(step * i);
          return SalesPoint(
            bucketStart: bucketDate,
            label: labelFor(bucketDate),
            amount: totalsByKey[bucketDate] ?? 0.0,
          );
        }(),
    ];
  }

  List<SalesPoint> get dailySales => _bucketed(
    count: 14,
    step: const Duration(days: 1),
    keyFor: (d) => DateTime(d.year, d.month, d.day),
    labelFor: (d) => '${d.day}/${d.month}',
  );

  List<SalesPoint> get weeklySales => _bucketed(
    count: 8,
    step: const Duration(days: 7),
    keyFor: _startOfWeek,
    labelFor: (d) => '${d.day}/${d.month}',
  );

  static const _monthLabels = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  List<SalesPoint> get monthlySales {
    final now = DateTime.now();
    final totalsByKey = <DateTime, double>{};
    for (final e in _revenueEvents) {
      final key = DateTime(e.date.year, e.date.month);
      totalsByKey[key] = (totalsByKey[key] ?? 0) + e.amount;
    }
    return [
      for (int i = 5; i >= 0; i--)
        () {
          final d = DateTime(now.year, now.month - i);
          final key = DateTime(d.year, d.month);
          return SalesPoint(
            bucketStart: key,
            label: _monthLabels[d.month - 1],
            amount: totalsByKey[key] ?? 0.0,
          );
        }(),
    ];
  }

  List<SalesPoint> get currentSales {
    switch (range) {
      case SalesRange.daily:
        return dailySales;
      case SalesRange.weekly:
        return weeklySales;
      case SalesRange.monthly:
        return monthlySales;
    }
  }

  //  TOP PACKAGES (by booking count, all statuses; revenue counts only confirmed/completed)
  List<PackageStat> get topPackages {
    final byId = <String, PackageStat>{};
    for (final b in _bookings) {
      final pkg = b["package"];
      if (pkg == null) continue;
      final id = pkg["id"] as String;
      final existing = byId[id];
      final isRevenue = _isRevenueStatus(b["status"] as String?);
      byId[id] = PackageStat(
        id: id,
        title: (pkg["title"] as String?) ?? "-",
        category: pkg["category"] as String?,
        bookingCount: (existing?.bookingCount ?? 0) + 1,
        revenue: (existing?.revenue ?? 0) + (isRevenue ? _priceOf(b) : 0),
      );
    }
    final list = byId.values.toList()
      ..sort((a, b) => b.bookingCount.compareTo(a.bookingCount));
    return list.take(5).toList();
  }

  //  CATEGORY BREAKDOWN (booking revenue + completed custom-request budgets)
  List<CategoryStat> get categoryBreakdown {
    final byCategory = <String, CategoryStat>{};
    for (final e in _revenueEvents) {
      final cat = e.category;
      if (cat == null) continue;
      final existing = byCategory[cat];
      byCategory[cat] = CategoryStat(
        category: cat,
        label: categoryLabel(cat, _categories),
        bookingCount: (existing?.bookingCount ?? 0) + 1,
        revenue: (existing?.revenue ?? 0) + e.amount,
      );
    }
    final list = byCategory.values.toList()
      ..sort((a, b) => b.revenue.compareTo(a.revenue));
    return list.take(6).toList();
  }
}
