import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import '../../../data/repositories/company_repository.dart';
import '../../../core/network/api_service.dart';

class CompanyViewModel extends ChangeNotifier {
  final CompanyRepository _repo = CompanyRepository();

  bool _loading = true;
  String? _error;
  bool _saving = false;
  Map<String, dynamic>? _company;

  bool get loading => _loading;
  String? get error => _error;
  bool get saving => _saving;
  Map<String, dynamic>? get company => _company;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _company = await _repo.fetchCompany();
    } catch (err) {
      _error = err.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> save({
    required String name,
    required String about,
    required String phone,
    required String email,
    required String address,
    required String facebook,
    required String instagram,
    required String whatsapp,
    required List<String> services,
    PlatformFile? logo,
  }) async {
    _saving = true;
    notifyListeners();
    try {
      await _repo.updateCompany(
        name: name,
        about: about,
        phone: phone,
        email: email,
        address: address,
        facebook: facebook,
        instagram: instagram,
        whatsapp: whatsapp,
        services: services,
        logo: logo,
      );
      await load();
      return null; // success
    } on ApiException catch (err) {
      return err.toString();
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
