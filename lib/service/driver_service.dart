import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class DriverService {
  static const String baseUrl = "http://vangoph.com/api";

  /// Build a full URL for files like "uploads/drivers/xxx.jpg"
  static String fileUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    final cleaned = path.startsWith('/') ? path.substring(1) : path;
    return "$baseUrl/$cleaned";
  }

  /// Safer JSON decode (detects HTML error pages)
  static dynamic _decodeBody(String body) {
    final trimmed = body.trimLeft();
    if (!(trimmed.startsWith('{') || trimmed.startsWith('['))) {
      throw FormatException("Unexpected character (server did not return JSON): $body");
    }
    return json.decode(body);
  }

  /// Fetch drivers (optionally scoped by terminalId)
  static Future<List<Map<String, dynamic>>> getDrivers({int? terminalId}) async {
    var url = "$baseUrl/get_drivers.php";
    if (terminalId != null) url += "?terminalId=$terminalId";

    final res = await http.get(Uri.parse(url));
    if (res.statusCode != 200) {
      throw Exception("HTTP ${res.statusCode}: ${res.body}");
    }
    final data = _decodeBody(res.body);
    if (data is Map && data['success'] == true && data['drivers'] is List) {
      return List<Map<String, dynamic>>.from(
        (data['drivers'] as List).map((e) => Map<String, dynamic>.from(e as Map)),
      );
    }
    throw Exception((data is Map ? (data['message'] ?? data['error']) : null) ?? 'Invalid API response');
  }

  /// Multipart add (kept from your working flow)
  static Future<bool> addDriverWithFiles({
    required Map<String, String> fields,
    required Map<String, File> files,
  }) async {
    final uri = Uri.parse("$baseUrl/add_driver.php");
    final req = http.MultipartRequest('POST', uri)
      ..headers['Accept'] = 'application/json'
      ..fields.addAll(fields);

    for (final e in files.entries) {
      req.files.add(await http.MultipartFile.fromPath(
        e.key,
        e.value.path,
        filename: e.value.path.split('/').last,
        contentType: MediaType('image', 'jpeg'),
      ));
    }

    final sent = await req.send();
    final body = await sent.stream.bytesToString();
    if (sent.statusCode != 200) {
      throw Exception("HTTP ${sent.statusCode}: $body");
    }
    final data = _decodeBody(body);
    if (data is Map && data['success'] == true) return true;
    throw Exception((data is Map ? data['message'] : null) ?? 'Server error');
  }

  /// Toggle driver status (requires api/update_driver_status.php on backend)
  /// Expects JSON: {success:true}
  static Future<bool> setDriverStatus({required int driverId, required bool active}) async {
    final res = await http.post(
      Uri.parse("$baseUrl/update_driver_status.php"),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: json.encode({'driverId': driverId, 'status': active ? 'Active' : 'Inactive'}),
    );
    if (res.statusCode != 200) {
      throw Exception("HTTP ${res.statusCode}: ${res.body}");
    }
    final data = _decodeBody(res.body);
    return data is Map && data['success'] == true;
  }
}
