import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import '../../../data/repositories/packages_repository.dart';
import '../../../core/network/api_service.dart';

class PackagesViewModel extends ChangeNotifier {
  final PackagesRepository _repo = PackagesRepository();

  bool _loading = true;
  String? _error;
  List _packages = [];
  List<Map<String, String>> _categories = [];
  bool _submitting = false;

  bool get loading => _loading;
  String? get error => _error;
  List get packages => _packages;
  List<Map<String, String>> get categories => _categories;
  bool get submitting => _submitting;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _repo.fetchPackages();
      _packages = data.packages;
      _categories = data.categories;
    } catch (err) {
      _error = err.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> addPackage({
    required String title,
    required String price,
    required String? category,
    required bool isFeatured,
    required String description,
    List<PlatformFile>? images,
  }) async {
    if (title.trim().isEmpty || price.trim().isEmpty) {
      return "Title and price required";
    }
    _submitting = true;
    notifyListeners();
    try {
      await _repo.addPackage(
        title: title,
        price: price,
        category: category ?? "",
        isFeatured: isFeatured,
        description: description,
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

  Future<String?> updatePackage({
    required String id,
    required String title,
    required String price,
    required String? category,
  }) async {
    try {
      await _repo.updatePackage(
        id: id,
        title: title,
        price: price,
        category: category ?? "",
      );
      await load();
      return null;
    } on ApiException catch (err) {
      return err.toString();
    }
  }

  Future<String?> deletePackage(String id) async {
    try {
      await _repo.deletePackage(id);
      await load();
      return null;
    } on ApiException catch (err) {
      return err.toString();
    }
  }
}
