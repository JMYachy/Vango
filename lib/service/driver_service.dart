import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class DriverService {
  static const String baseUrl = "https://vangoph.com/api";

  static String fileUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    final cleaned = path.startsWith('/') ? path.substring(1) : path;
    return "$baseUrl/$cleaned";
  }

  static dynamic _decodeBody(String body) {
    final trimmed = body.trimLeft();
    if (!(trimmed.startsWith('{') || trimmed.startsWith('['))) {
      throw FormatException("Unexpected response: $body");
    }
    return json.decode(body);
  }

  /// Fetch drivers
  static Future<List<Map<String, dynamic>>> getDrivers({int? terminalId}) async {
    var url = "$baseUrl/get_drivers.php";
    if (terminalId != null) url += "?terminalId=$terminalId";

    final res = await http.get(Uri.parse(url));
    if (res.statusCode != 200) {
      throw Exception("HTTP ${res.statusCode}: ${res.body}");
    }
    final data = _decodeBody(res.body);
    if (data is Map && data['success'] == true && data['drivers'] is List) {
      return List<Map<String, dynamic>>.from(data['drivers']);
    }
    throw Exception("Invalid API response");
  }

  /// Add driver with files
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
    return data is Map && data['success'] == true;
  }

  /// Update driver status
  static Future<bool> setDriverStatus({
    required int driverId,
    required bool active,
  }) async {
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
