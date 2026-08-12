import '../../core/network/api_service.dart';

class AuthResult {
  final String token;
  final Map<String, dynamic> user;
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
    final user = Map<String, dynamic>.from(data["user"]);
    if (user["role"] != "admin") {
      throw ApiException("This account is not an admin.");
    }
    return AuthResult(token: data["token"] as String, user: user);
  }

  Future<String> forgotPassword({required String email}) async {
    final data = await apiFetch(
      "/auth/forgot-password",
      method: "POST",
      body: {"email": email},
    );
    return (data is Map && data["message"] != null)
        ? data["message"] as String
        : "Reset code sent.";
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
        : "Password reset.";
  }
}
