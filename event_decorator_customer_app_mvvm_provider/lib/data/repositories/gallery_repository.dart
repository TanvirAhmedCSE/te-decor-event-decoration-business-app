import '../../core/network/api_service.dart';

class GalleryData {
  final List gallery;
  final List<Map<String, String>> categories;
  const GalleryData({required this.gallery, required this.categories});
}

class GalleryRepository {
  Future<GalleryData> fetchGallery(String? category) async {
    final results = await Future.wait([
      apiFetch("/gallery${category != null ? "?category=$category" : ""}"),
      fetchCategories(),
    ]);
    return GalleryData(
      gallery: results[0] as List,
      categories: results[1] as List<Map<String, String>>,
    );
  }
}
