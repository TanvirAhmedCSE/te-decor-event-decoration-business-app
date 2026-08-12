import 'package:flutter/foundation.dart';
import '../../../data/repositories/home_repository.dart';

class HomeViewModel extends ChangeNotifier {
  final HomeRepository _repo = HomeRepository();

  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _company;
  List _featured = [];
  List _gallery = [];

  bool get loading => _loading;
  String? get error => _error;
  Map<String, dynamic>? get company => _company;
  List get featured => _featured;
  List get gallery => _gallery;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _repo.fetchHome();
      _company = data.company;
      _featured = data.featured;
      _gallery = data.gallery;
    } catch (err) {
      _error = err.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
