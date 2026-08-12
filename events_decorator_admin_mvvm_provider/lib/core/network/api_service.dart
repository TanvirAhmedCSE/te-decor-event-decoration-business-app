import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

const String apiBase = "https://api.example.com/api";
const String socketUrl = "https://api.example.com";

//  TOKEN / USER
String? adminToken;
Map<String, dynamic>? adminUser;

Future<void> loadSavedSession() async {
  final prefs = await SharedPreferences.getInstance();
  adminToken = prefs.getString("admin_token");
  final userStr = prefs.getString("admin_user");
  adminUser = userStr != null ? jsonDecode(userStr) : null;
}

Future<void> saveSession(String token, Map<String, dynamic> user) async {
  adminToken = token;
  adminUser = user;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString("admin_token", token);
  await prefs.setString("admin_user", jsonEncode(user));
}

Future<void> clearSession() async {
  adminToken = null;
  adminUser = null;
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove("admin_token");
  await prefs.remove("admin_user");
}

//  CORE FETCH
class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

Future<dynamic> apiFetch(
  String path, {
  String method = "GET",
  Map<String, dynamic>? body,
  bool isForm = false,
  Map<String, String>? fields,
  Map<String, List<int>>? fileBytes, // file bytes (single file)
  Map<String, String>? fileNames, // filename
  Map<String, List<List<int>>>? multiFileBytes, // list of file bytes
  Map<String, List<String>>? multiFileNames, // list of filenames
}) async {
  final uri = Uri.parse(apiBase + path);

  http.Response res;

  if (isForm) {
    final request = http.MultipartRequest(method, uri);
    if (adminToken != null) {
      request.headers["Authorization"] = "Bearer $adminToken";
    }
    if (fields != null) {
      request.fields.addAll(fields);
    }
    if (fileBytes != null) {
      fileBytes.forEach((field, bytes) {
        request.files.add(
          http.MultipartFile.fromBytes(
            field,
            bytes,
            filename: fileNames?[field] ?? "upload",
          ),
        );
      });
    }
    if (multiFileBytes != null) {
      multiFileBytes.forEach((field, list) {
        for (int i = 0; i < list.length; i++) {
          final name =
              (multiFileNames?[field] != null &&
                  i < multiFileNames![field]!.length)
              ? multiFileNames[field]![i]
              : "upload_$i";
          request.files.add(
            http.MultipartFile.fromBytes(field, list[i], filename: name),
          );
        }
      });
    }
    final streamed = await request.send();
    res = await http.Response.fromStream(streamed);
  } else {
    final headers = <String, String>{};
    if (adminToken != null) headers["Authorization"] = "Bearer $adminToken";
    if (body != null) headers["Content-Type"] = "application/json";

    switch (method) {
      case "POST":
        res = await http.post(
          uri,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        );
        break;
      case "PUT":
        res = await http.put(
          uri,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        );
        break;
      case "PATCH":
        res = await http.patch(
          uri,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        );
        break;
      case "DELETE":
        res = await http.delete(
          uri,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        );
        break;
      default:
        res = await http.get(uri, headers: headers);
    }
  }

  dynamic data;
  try {
    data = res.body.isNotEmpty ? jsonDecode(res.body) : {};
  } catch (e) {
    data = {};
  }

  if (res.statusCode < 200 || res.statusCode >= 300) {
    final msg = (data is Map && data["message"] != null)
        ? data["message"]
        : "Request failed (${res.statusCode})";
    throw ApiException(msg);
  }

  return data;
}

//  SHARED CATEGORIES (Package and Gallery)
// Fetched from /api/categories so both admin panel and customer app read the
// same list from one place. Each item: {"value": "WEDDING", "label": "Wedding"}.
Future<List<Map<String, String>>> fetchCategories() async {
  final data = await apiFetch("/categories");
  return (data as List)
      .map<Map<String, String>>(
        (c) => {"value": c["value"] as String, "label": c["label"] as String},
      )
      .toList();
}

String categoryLabel(String? value, List<Map<String, String>> categories) {
  if (value == null || value.isEmpty) return "-";
  final match = categories.firstWhere(
    (c) => c["value"] == value,
    orElse: () => {"value": value, "label": value},
  );
  return match["label"] ?? value;
}

//  FORMAT HELPERS (mirrors fmtDate / statusBadge)
String fmtDate(String? d) {
  if (d == null) return "-";
  final dt = DateTime.tryParse(d);
  if (dt == null) return "-";
  final local = dt.toLocal();
  final date =
      "${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}";
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final ampm = local.hour >= 12 ? "PM" : "AM";
  final minute = local.minute.toString().padLeft(2, '0');
  return "$date $hour:$minute $ampm";
}

//  APP-LEVEL SOCKET SINGLETON
io.Socket? appSocket;

void initAppSocket() {
  if (appSocket != null) {
    appSocket!.clearListeners();
    appSocket!.disconnect();
    appSocket!.dispose();
    appSocket = null;
  }

  appSocket = io.io(
    socketUrl,
    io.OptionBuilder()
        .setTransports(['websocket'])
        .setAuth({'token': adminToken})
        .disableAutoConnect()
        .enableForceNew()
        .build(),
  );
  appSocket!.connect();
}

void disposeAppSocket() {
  appSocket?.clearListeners();
  appSocket?.disconnect();
  appSocket?.dispose();
  appSocket = null;
}
