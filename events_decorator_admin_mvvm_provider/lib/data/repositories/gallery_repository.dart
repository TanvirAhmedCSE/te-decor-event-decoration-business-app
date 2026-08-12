import 'package:file_picker/file_picker.dart';
import '../../core/network/api_service.dart';

class GalleryData {
  final List items;
  final List<Map<String, String>> categories;
  const GalleryData({required this.items, required this.categories});
}

class GalleryRepository {
  Future<GalleryData> fetchGallery() async {
    final results = await Future.wait([
      apiFetch("/gallery"),
      fetchCategories(),
    ]);
    return GalleryData(
      items: results[0] as List,
      categories: results[1] as List<Map<String, String>>,
    );
  }

  Future<void> uploadImages({
    required String category,
    required String caption,
    required List<PlatformFile> images,
  }) async {
    await apiFetch(
      "/gallery",
      method: "POST",
      isForm: true,
      fields: {"category": category, "caption": caption},
      multiFileBytes: {"images": images.map((f) => f.bytes!.toList()).toList()},
      multiFileNames: {"images": images.map((f) => f.name).toList()},
    );
  }

  Future<void> deleteItem(String id) async {
    await apiFetch("/gallery/$id", method: "DELETE");
  }
}
