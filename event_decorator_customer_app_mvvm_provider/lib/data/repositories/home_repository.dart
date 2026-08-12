import '../../core/network/api_service.dart';

class HomeData {
  final Map<String, dynamic>? company;
  final List featured;
  final List gallery;
  const HomeData({
    required this.company,
    required this.featured,
    required this.gallery,
  });
}

class HomeRepository {
  Future<HomeData> fetchHome() async {
    final results = await Future.wait([
      apiFetch("/company"),
      apiFetch("/packages?featured=true"),
      apiFetch("/gallery"),
    ]);
    final gallery = results[2] as List;
    return HomeData(
      company: results[0] as Map<String, dynamic>?,
      featured: results[1] as List,
      gallery: gallery.length > 8 ? gallery.sublist(0, 8) : gallery,
    );
  }
}
