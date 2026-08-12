import 'package:file_picker/file_picker.dart';
import '../../core/network/api_service.dart';

class PackagesData {
  final List packages;
  final List<Map<String, String>> categories;
  const PackagesData({required this.packages, required this.categories});
}

class PackagesRepository {
  Future<PackagesData> fetchPackages() async {
    final results = await Future.wait([
      apiFetch("/packages"),
      fetchCategories(),
    ]);
    return PackagesData(
      packages: results[0] as List,
      categories: results[1] as List<Map<String, String>>,
    );
  }

  Future<void> addPackage({
    required String title,
    required String price,
    required String category,
    required bool isFeatured,
    required String description,
    List<PlatformFile>? images,
  }) async {
    await apiFetch(
      "/packages",
      method: "POST",
      isForm: true,
      fields: {
        "title": title,
        "price": price,
        "category": category,
        "isFeatured": isFeatured.toString(),
        "description": description,
      },
      multiFileBytes: (images != null && images.isNotEmpty)
          ? {"images": images.map((f) => f.bytes!.toList()).toList()}
          : null,
      multiFileNames: (images != null && images.isNotEmpty)
          ? {"images": images.map((f) => f.name).toList()}
          : null,
    );
  }

  Future<void> updatePackage({
    required String id,
    required String title,
    required String price,
    required String category,
  }) async {
    await apiFetch(
      "/packages/$id",
      method: "PUT",
      isForm: true,
      fields: {"title": title, "price": price, "category": category},
    );
  }

  Future<void> deletePackage(String id) async {
    await apiFetch("/packages/$id", method: "DELETE");
  }
}
