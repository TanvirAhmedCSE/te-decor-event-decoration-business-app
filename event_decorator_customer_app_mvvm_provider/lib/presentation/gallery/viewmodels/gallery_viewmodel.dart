import 'package:flutter/foundation.dart';
import '../../../data/repositories/gallery_repository.dart';

class GalleryViewModel extends ChangeNotifier {
  final GalleryRepository _repo = GalleryRepository();

  bool _loading = true;
  String? _error;
  List _gallery = [];
  List<Map<String, String>> _categories = [];
  String? _selectedCategory;

  bool get loading => _loading;
  String? get error => _error;
  List get gallery => _gallery;
  List<Map<String, String>> get categories => _categories;
  String? get selectedCategory => _selectedCategory;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _repo.fetchGallery(_selectedCategory);
      _gallery = data.gallery;
      _categories = data.categories;
    } catch (err) {
      _error = err.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void filterByCategory(String? category) {
    _selectedCategory = category;
    load();
  }
}
