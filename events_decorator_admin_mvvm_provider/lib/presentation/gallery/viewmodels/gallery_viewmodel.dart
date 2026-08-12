import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import '../../../data/repositories/gallery_repository.dart';
import '../../../core/network/api_service.dart';

class GalleryViewModel extends ChangeNotifier {
  final GalleryRepository _repo = GalleryRepository();

  bool _loading = true;
  String? _error;
  List _items = [];
  List<Map<String, String>> _categories = [];
  bool _submitting = false;

  bool get loading => _loading;
  String? get error => _error;
  List get items => _items;
  List<Map<String, String>> get categories => _categories;
  bool get submitting => _submitting;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _repo.fetchGallery();
      _items = data.items;
      _categories = data.categories;
    } catch (err) {
      _error = err.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> upload({
    required String? category,
    required String caption,
    required List<PlatformFile> images,
  }) async {
    if (images.isEmpty) {
      return "Select at least one image";
    }
    _submitting = true;
    notifyListeners();
    try {
      await _repo.uploadImages(
        category: category ?? "",
        caption: caption,
        images: images,
      );
      await load();
      return null; // success
    } on ApiException catch (err) {
      return err.toString();
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  Future<String?> deleteItem(String id) async {
    try {
      await _repo.deleteItem(id);
      await load();
      return null;
    } on ApiException catch (err) {
      return err.toString();
    }
  }
}
