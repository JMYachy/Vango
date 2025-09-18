import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class VanService {
  static const String baseUrl = "http://vangoph.com/api"; // add :8080 if needed

  /// Convert relative file paths like "uploads/xxx.jpg" to a full URL.
  static String fileUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    final cleaned = path.startsWith('/') ? path.substring(1) : path;
    return "$baseUrl/$cleaned";
  }

  /// Fetch vans (optionally by terminalId)
  static Future<List<Map<String, dynamic>>> fetchVans({int? terminalId}) async {
    String url = "$baseUrl/get_vans.php";
    if (terminalId != null) url += "?terminalId=$terminalId";

    final res = await http.get(Uri.parse(url), headers: {'Accept': 'application/json'});
    if (res.statusCode != 200) {
      throw Exception("Failed to fetch vans: ${res.statusCode}");
    }

    dynamic body;
    try {
      body = json.decode(utf8.decode(res.bodyBytes));
    } catch (_) {
      throw Exception("Invalid JSON from get_vans.php");
    }

    if (body is Map && body["success"] == true) {
      final list = (body["data"] ?? body["vans"]);
      if (list is List) {
        return List<Map<String, dynamic>>.from(
          list.map((e) => Map<String, dynamic>.from(e as Map)),
        );
      }
    }
    throw Exception(
      body is Map ? (body["message"] ?? "Invalid API response") : "Invalid API response",
    );
  }

  /// Fetch cooperatives -> always list of maps {cooperativeId, name, address, status}
  static Future<List<Map<String, dynamic>>> fetchCooperatives() async {
    final res = await http.get(
      Uri.parse("$baseUrl/get_cooperatives.php"),
      headers: const {'Accept': 'application/json'},
    );
    if (res.statusCode != 200) {
      throw Exception("Failed to fetch cooperatives: ${res.statusCode}");
    }

    dynamic body;
    try {
      body = json.decode(utf8.decode(res.bodyBytes));
    } catch (_) {
      throw Exception("Non-JSON response from get_cooperatives.php");
    }

    if (body is! Map || body["success"] != true || body["cooperatives"] is! List) {
      throw Exception(
        body is Map ? (body["message"] ?? "Invalid cooperatives response") : "Invalid cooperatives response",
      );
    }

    int _asInt(dynamic v) => v is int ? v : int.tryParse(v?.toString() ?? "") ?? 0;
    String _asStr(dynamic v) => v?.toString() ?? "";

    return (body["cooperatives"] as List).map<Map<String, dynamic>>((item) {
      if (item is Map) {
        final m = Map<String, dynamic>.from(item);
        return {
          "cooperativeId": _asInt(m["cooperativeId"]),
          "name": _asStr(m["name"] ?? m["cooperative"]),
          "address": _asStr(m["address"]),
          "status": _asStr(m["status"]),
        };
      }
      return {"cooperativeId": 0, "name": _asStr(item), "address": "", "status": ""};
    }).toList();
  }

  /// Pick a sensible image content-type from a file path.
  static MediaType _contentTypeForPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return MediaType('image', 'png');
    if (lower.endsWith('.webp')) return MediaType('image', 'webp');
    if (lower.endsWith('.gif')) return MediaType('image', 'gif');
    // default
    return MediaType('image', 'jpeg');
  }

  /// Add van + images using multipart/form-data.
  /// Returns the full server JSON so UI can show the message.
  static Future<Map<String, dynamic>> addVanWithFiles({
    required Map<String, String> fields,
    required Map<String, File> files,
  }) async {
    final uri = Uri.parse("$baseUrl/add_van.php");
    final req = http.MultipartRequest('POST', uri)
      ..headers['Accept'] = 'application/json';

    // text fields
    req.fields.addAll(fields);

    // image files
    for (final e in files.entries) {
      final file = e.value;
      final filename = file.path.split(Platform.pathSeparator).last;
      req.files.add(
        await http.MultipartFile.fromPath(
          e.key,
          file.path,
          filename: filename,
          contentType: _contentTypeForPath(filename),
        ),
      );
    }

    final resp = await req.send();
    final body = await resp.stream.bytesToString();

    if (resp.statusCode != 200) {
      throw Exception("HTTP ${resp.statusCode}: $body");
    }

    try {
      return json.decode(body) as Map<String, dynamic>;
    } catch (_) {
      throw Exception("Non-JSON from add_van.php: $body");
    }
  }

  /// Toggle van status
  /// Backend: api/set_van_status.php
  /// Sends: { vanId: 123, active: true/false }
  static Future<bool> setVanStatus({
    required int vanId,
    required bool active,
  }) async {
    final res = await http.post(
      Uri.parse("$baseUrl/set_van_status.php"),
      headers: const {"Content-Type": "application/json", "Accept": "application/json"},
      body: json.encode({"vanId": vanId, "active": active}),
    );
    if (res.statusCode != 200) {
      throw Exception("Failed to update status: ${res.statusCode}");
    }
    final data = json.decode(utf8.decode(res.bodyBytes));
    if (data is Map && data["success"] == true) return true;
    throw Exception(data is Map ? (data["message"] ?? "Unknown error") : "Unknown error");
  }
}
