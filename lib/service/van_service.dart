import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class VanService {
  // ✅ Use HTTPS to avoid 301 redirect
  static const String baseUrl = "https://vangoph.com/api";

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

  /// Fetch cooperatives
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
        body is Map
            ? (body["message"] ?? "Invalid cooperatives response")
            : "Invalid cooperatives response",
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

  static MediaType _contentTypeForPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return MediaType('image', 'png');
    if (lower.endsWith('.webp')) return MediaType('image', 'webp');
    if (lower.endsWith('.gif')) return MediaType('image', 'gif');
    return MediaType('image', 'jpeg');
  }

  /// ✅ FIXED: Add van using HTTPS and correct JSON handling
  static Future<Map<String, dynamic>> addVanWithFiles({
    required Map<String, String> fields,
    required Map<String, File> files,
  }) async {
    final uri = Uri.parse("$baseUrl/add_van.php");

    final req = http.MultipartRequest('POST', uri)
      ..headers['Accept'] = 'application/json';

    req.fields.addAll(fields);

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

    // ✅ Handle redirects & HTTPS properly
    final resp = await req.send();

    if (resp.isRedirect || resp.statusCode == 301 || resp.statusCode == 302) {
      throw Exception("Server redirected (HTTP ${resp.statusCode}) — check URL or HTTPS setup.");
    }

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
