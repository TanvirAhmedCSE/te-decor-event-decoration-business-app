import '../../core/network/api_service.dart';

class DashboardStats {
  final int totalBookings;
  final int pendingBookings;
  final int totalRequests;
  final double totalRevenue;
  final int totalReviews;
  final double averageRating;

  const DashboardStats({
    required this.totalBookings,
    required this.pendingBookings,
    required this.totalRequests,
    required this.totalRevenue,
    required this.totalReviews,
    required this.averageRating,
  });
}

class DashboardRepository {
  Future<DashboardStats> fetchStats() async {
    final results = await Future.wait([
      apiFetch("/bookings"),
      apiFetch("/custom-requests"),
      apiFetch("/reviews"),
    ]);
    final bookings = results[0] as List;
    final requests = results[1] as List;
    final reviews = results[2] as List;

    final pending = bookings.where((b) => b["status"] == "pending").length;

    // Revenue only counts bookings/requests that actually went through
    final bookingRevenue = bookings
        .where((b) => b["status"] == "confirmed" || b["status"] == "completed")
        .fold<double>(0.0, (sum, b) {
          final pkg = b["package"];
          if (pkg == null) return sum;
          final p = pkg["price"];
          final price = p is num
              ? p.toDouble()
              : double.tryParse(p.toString()) ?? 0.0;
          return sum + price;
        });

    final requestRevenue = requests
        .where((r) => r["status"] == "completed")
        .fold<double>(0.0, (sum, r) {
          final b = r["budget"];
          if (b == null) return sum;
          final budget = b is num
              ? b.toDouble()
              : double.tryParse(b.toString()) ?? 0.0;
          return sum + budget;
        });

    final revenue = bookingRevenue + requestRevenue;

    final avgRating = reviews.isEmpty
        ? 0.0
        : reviews.fold<num>(0, (s, r) => s + ((r["rating"] as num?) ?? 0)) /
              reviews.length;

    return DashboardStats(
      totalBookings: bookings.length,
      pendingBookings: pending,
      totalRequests: requests.length,
      totalRevenue: revenue,
      totalReviews: reviews.length,
      averageRating: avgRating.toDouble(),
    );
  }
}
