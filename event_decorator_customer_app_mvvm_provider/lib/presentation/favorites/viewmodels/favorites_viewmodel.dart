import 'package:flutter/foundation.dart';
import '../../../data/repositories/favorites_repository.dart';
import '../../../core/network/api_service.dart';

class FavoritesViewModel extends ChangeNotifier {
  final FavoritesRepository _repo = FavoritesRepository();

  bool _loading = true;
  String? _error;
  List _favorites = [];
  final Set<String> _favoriteInFlight = {};

  bool get loading => _loading;
  String? get error => _error;
  List get favorites => _favorites;

  bool isBusy(String id) => _favoriteInFlight.contains(id);

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _favorites = await _repo.fetchFavorites();
    } catch (err) {
      _error = err.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> removeFavorite(String packageId) async {
    _favoriteInFlight.add(packageId);
    notifyListeners();
    try {
      await _repo.removeFavorite(packageId);
      _favorites.removeWhere((p) => p["id"] == packageId);
      return null; // success, no error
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
      return null;
    } on ApiException catch (err) {
      return err.toString();
    }
  }
}
