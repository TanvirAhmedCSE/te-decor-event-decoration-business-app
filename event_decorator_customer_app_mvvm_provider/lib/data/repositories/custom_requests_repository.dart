import 'package:image_picker/image_picker.dart';
import '../../core/network/api_service.dart';

class CustomRequestsRepository {
  Future<List> fetchMyRequests(String statusFilter) async {
    final path =
        "/custom-requests/me${statusFilter.isNotEmpty ? "?status=$statusFilter" : ""}";
    return await apiFetch(path);
  }

  Future<List<Map<String, String>>> fetchCategoriesList() async {
    return await fetchCategories();
  }

  Future<void> cancelRequest(String id) async {
    await apiFetch("/custom-requests/$id", method: "DELETE");
  }

  Future<void> submitRequest({
    required String eventType,
    required String budget,
    required String eventDate,
    required String venue,
    required String description,
    List<XFile>? images,
  }) async {
    await apiFetch(
      "/custom-requests",
      method: "POST",
      isForm: true,
      fields: {
        "eventType": eventType,
        "budget": budget,
        "eventDate": eventDate,
        "venue": venue,
        "description": description,
      },
      multiFileBytes: (images != null && images.isNotEmpty)
          ? {"images": await Future.wait(images.map((f) => f.readAsBytes()))}
          : null,
      multiFileNames: (images != null && images.isNotEmpty)
          ? {"images": images.map((f) => f.name).toList()}
          : null,
    );
  }
}
