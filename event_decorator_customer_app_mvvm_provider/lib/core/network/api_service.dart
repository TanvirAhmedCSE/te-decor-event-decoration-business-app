import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

//  HIVE INIT & CONFIG
const String apiBase = "https://api.example.com/api";
const String socketUrl = "https://api.example.com";

late Box<dynamic> _sessionBox;

Future<void> initHive() async {
  await Hive.initFlutter();
  _sessionBox = await Hive.openBox('session');
}

//  TOKEN / USER
String? customerToken;
Map<String, dynamic>? customerUser;

Future<void> loadSavedSession() async {
  customerToken = _sessionBox.get('customer_token');
  final userStr = _sessionBox.get('customer_user');
  customerUser = userStr != null ? jsonDecode(userStr) : null;
}

Future<void> saveSession(String token, Map<String, dynamic> user) async {
  customerToken = token;
  customerUser = user;
  await _sessionBox.put('customer_token', token);
  await _sessionBox.put('customer_user', jsonEncode(user));
}

Future<void> clearSession() async {
  customerToken = null;
  customerUser = null;
  await _sessionBox.delete('customer_token');
  await _sessionBox.delete('customer_user');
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
        .setAuth({'token': customerToken})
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
  Map<String, List<int>>? fileBytes,
  Map<String, String>? fileNames,
  Map<String, List<List<int>>>? multiFileBytes,
  Map<String, List<String>>? multiFileNames,
}) async {
  final uri = Uri.parse(apiBase + path);

  http.Response res;

  if (isForm) {
    final request = http.MultipartRequest(method, uri);
    if (customerToken != null) {
      request.headers["Authorization"] = "Bearer $customerToken";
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
    if (customerToken != null)
      headers["Authorization"] = "Bearer $customerToken";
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

//  HELPERS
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

String fmtDateOnly(String? d) {
  if (d == null) return "-";
  final dt = DateTime.tryParse(d);
  if (dt == null) return "-";
  final local = dt.toLocal();
  return "${local.day}/${local.month}/${local.year}";
}
