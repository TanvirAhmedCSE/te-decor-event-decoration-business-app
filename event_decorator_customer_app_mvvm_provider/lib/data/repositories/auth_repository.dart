import '../../core/network/api_service.dart';
import '../models/user_model.dart';

class AuthResult {
  final String token;
  final UserModel user;
  const AuthResult({required this.token, required this.user});
}

class AuthRepository {
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final data = await apiFetch(
      "/auth/login",
      method: "POST",
      body: {"email": email, "password": password},
    );
    return AuthResult(
      token: data["token"] as String,
      user: UserModel.fromJson(Map<String, dynamic>.from(data["user"])),
    );
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    await apiFetch(
      "/auth/register",
      method: "POST",
      body: {
        "name": name,
        "email": email,
        "password": password,
        "phone": (phone == null || phone.isEmpty) ? null : phone,
      },
    );
  }

  Future<void> verifyEmail({
    required String email,
    required String code,
  }) async {
    await apiFetch(
      "/auth/verify-email",
      method: "POST",
      body: {"email": email, "code": code},
    );
  }

  Future<String> forgotPassword({required String email}) async {
    final data = await apiFetch(
      "/auth/forgot-password",
      method: "POST",
      body: {"email": email},
    );
    return (data is Map && data["message"] != null)
        ? data["message"] as String
        : "Reset code sent to your email";
  }

  Future<String> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final data = await apiFetch(
      "/auth/reset-password",
      method: "POST",
      body: {"email": email, "code": code, "newPassword": newPassword},
    );
    return (data is Map && data["message"] != null)
        ? data["message"] as String
        : "Password reset successfully";
  }
}
