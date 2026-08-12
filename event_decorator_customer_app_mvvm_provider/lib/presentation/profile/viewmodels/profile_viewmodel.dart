import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/session/session_manager.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../../core/network/api_service.dart';

class ProfileViewModel extends ChangeNotifier {
  final ProfileRepository _repo = ProfileRepository();
  final SessionManager _session = SessionManager.instance;

  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _profile;
  bool _savingProfile = false;
  bool _savingPassword = false;

  bool get loading => _loading;
  String? get error => _error;
  Map<String, dynamic>? get profile => _profile;
  bool get savingProfile => _savingProfile;
  bool get savingPassword => _savingPassword;

  Future<void> loadProfile() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _profile = await _repo.fetchProfile();
    } catch (err) {
      _error = err.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> saveProfile({
    required String name,
    required String phone,
    XFile? avatar,
  }) async {
    _savingProfile = true;
    notifyListeners();
    try {
      final updatedUser = await _repo.updateProfile(
        name: name,
        phone: phone,
        avatar: avatar,
      );
      await _session.saveSession(_session.token!, {
        ...?_session.user,
        ...updatedUser,
      });
      await loadProfile();
      return null;
    } on ApiException catch (err) {
      return err.toString();
    } finally {
      _savingProfile = false;
      notifyListeners();
    }
  }

  Future<String?> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    _savingPassword = true;
    notifyListeners();
    try {
      await _repo.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );
      return null;
    } on ApiException catch (err) {
      return err.toString();
    } finally {
      _savingPassword = false;
      notifyListeners();
    }
  }
}
