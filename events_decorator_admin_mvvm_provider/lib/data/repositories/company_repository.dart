import 'package:file_picker/file_picker.dart';
import '../../core/network/api_service.dart';

class CompanyRepository {
  Future<Map<String, dynamic>> fetchCompany() async {
    return await apiFetch("/company");
  }

  Future<void> updateCompany({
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
    await apiFetch(
      "/company",
      method: "PUT",
      isForm: true,
      fields: {
        "name": name,
        "about": about,
        "phone": phone,
        "email": email,
        "address": address,
        "facebook": facebook,
        "instagram": instagram,
        "whatsapp": whatsapp,
        "services": services.isEmpty ? "[]" : _jsonEncodeList(services),
      },
      fileBytes: logo != null ? {"logo": logo.bytes!.toList()} : null,
      fileNames: logo != null ? {"logo": logo.name} : null,
    );
  }

  String _jsonEncodeList(List<String> list) {
    return '[${list.map((s) => '"${s.replaceAll('"', '\\"')}"').join(",")}]';
  }
}
