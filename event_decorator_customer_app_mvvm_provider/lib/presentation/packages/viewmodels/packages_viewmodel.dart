import 'package:flutter/foundation.dart';
import '../../../data/repositories/packages_repository.dart';
import '../../../core/network/api_service.dart';

class PackagesViewModel extends ChangeNotifier {
  final PackagesRepository _repo = PackagesRepository();

  bool _loading = false;

  bool _loaded = false;
  Future<void>? _loadFuture;
  String? _error;
  List _packages = [];
  List<Map<String, String>> _categories = [];
  Set<String> _favoriteIds = {};
  final Set<String> _favoriteInFlight = {};
  String? _selectedCategory;

  bool get loading => _loading;
  bool get loaded => _loaded;
  String? get error => _error;
  List get packages => _packages;
  List<Map<String, String>> get categories => _categories;
  String? get selectedCategory => _selectedCategory;

  bool isFavorite(String id) => _favoriteIds.contains(id);
  bool isFavoriteBusy(String id) => _favoriteInFlight.contains(id);

  List getFiltered(String search) {
    var filtered = _packages;
    if (_selectedCategory != null && _selectedCategory!.isNotEmpty) {
      filtered = filtered
          .where((p) => p["category"] == _selectedCategory)
          .toList();
    }
    final q = search.toLowerCase();
    if (q.isNotEmpty) {
      filtered = filtered
          .where(
            (p) =>
                (p["title"] ?? "").toLowerCase().contains(q) ||
                (p["description"] ?? "").toLowerCase().contains(q),
          )
          .toList();
    }
    return filtered;
  }

  Future<void> loadIfNeeded() {
    if (_loaded) return Future.value();
    return _loadFuture ??= load();
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _repo.fetchPackages();
      _packages = data.packages;
      _categories = data.categories;
      _favoriteIds = data.favoriteIds;
      _loaded = true;
    } catch (err) {
      _error = err.toString();
    } finally {
      _loading = false;
      _loadFuture = null;
      notifyListeners();
    }
  }

  void setCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<String?> toggleFavorite(String packageId) async {
    final isFav = _favoriteIds.contains(packageId);
    _favoriteInFlight.add(packageId);
    notifyListeners();
    try {
      if (isFav) {
        await _repo.removeFavorite(packageId);
        _favoriteIds.remove(packageId);
        return "Removed from favorites";
      } else {
        await _repo.addFavorite(packageId);
        _favoriteIds.add(packageId);
        return "Added to favorites";
      }
    } on ApiException catch (err) {
      return err.toString();
    } finally {
      _favoriteInFlight.remove(packageId);
      notifyListeners();
    }
  }

  Future<String?> createBooking({
    required String packageId,
    required String eventDate,
    required String venue,
    required int guestCount,
    String? note,
  }) async {
    try {
      await _repo.createBooking(
        packageId: packageId,
        eventDate: eventDate,
        venue: venue,
        guestCount: guestCount,
        note: note,
      );
      return null; // success
    } on ApiException catch (err) {
      return err.toString();
    }
  }
}
