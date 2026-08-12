import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/repositories/custom_requests_repository.dart';
import '../../../core/network/api_service.dart';

class CustomRequestFormViewModel extends ChangeNotifier {
  final CustomRequestsRepository _repo = CustomRequestsRepository();

  List<Map<String, String>> _categories = [];
  bool _submitting = false;

  List<Map<String, String>> get categories => _categories;
  bool get submitting => _submitting;

  Future<String?> loadCategories() async {
    try {
      _categories = await _repo.fetchCategoriesList();
      notifyListeners();
      return null;
    } on ApiException catch (err) {
      return err.toString();
    }
  }

  Future<String?> submit({
    required String? eventType,
    required String budget,
    required String eventDate,
    required String venue,
    required String description,
    List<XFile>? images,
  }) async {
    if (eventType == null ||
        budget.isEmpty ||
        eventDate.isEmpty ||
        venue.isEmpty) {
      return "Fill all required fields";
    }

    _submitting = true;
    notifyListeners();
    try {
      await _repo.submitRequest(
        eventType: eventType,
        budget: budget,
        eventDate: eventDate,
        venue: venue,
        description: description,
        images: images,
      );
      return null; // success
    } on ApiException catch (err) {
      return err.toString();
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }
}
