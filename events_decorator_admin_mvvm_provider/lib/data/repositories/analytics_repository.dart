import '../../core/network/api_service.dart';

class AnalyticsRawData {
  final List bookings;
  final List customRequests;
  final List packages;
  final List<Map<String, String>> categories;

  const AnalyticsRawData({
    required this.bookings,
    required this.customRequests,
    required this.packages,
    required this.categories,
  });
}

class AnalyticsRepository {
  Future<AnalyticsRawData> fetchRawData() async {
    final results = await Future.wait([
      apiFetch("/bookings"),
      apiFetch("/custom-requests"),
      apiFetch("/packages"),
      fetchCategories(),
    ]);

    return AnalyticsRawData(
      bookings: results[0] as List,
      customRequests: results[1] as List,
      packages: results[2] as List,
      categories: results[3] as List<Map<String, String>>,
    );
  }
}
