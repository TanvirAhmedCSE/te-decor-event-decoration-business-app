import 'package:image_picker/image_picker.dart';
import '../../core/network/api_service.dart';

class ProfileRepository {
  Future<Map<String, dynamic>> fetchProfile() async {
    return await apiFetch("/profile");
  }

  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String phone,
    XFile? avatar,
  }) async {
    return await apiFetch(
      "/profile",
      method: "PUT",
      isForm: true,
      fields: {"name": name, "phone": phone},
      fileBytes: avatar != null ? {"avatar": await avatar.readAsBytes()} : null,
      fileNames: avatar != null ? {"avatar": avatar.name} : null,
    );
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await apiFetch(
      "/auth/change-password",
      method: "POST",
      body: {"oldPassword": oldPassword, "newPassword": newPassword},
    );
  }
}
