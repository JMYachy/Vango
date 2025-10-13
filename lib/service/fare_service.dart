import 'dart:convert';
import 'package:http/http.dart' as http;

class FareService {
  // 🔒 Use HTTPS to avoid 301 redirect from http -> https
  static const String _baseUrl = "https://vangoph.com/api";

  // ---- helpers ----
  static Uri _u(String path, [Map<String, String>? qp]) {
    final root = _baseUrl.endsWith('/')
        ? _baseUrl.substring(0, _baseUrl.length - 1)
        : _baseUrl;
    final uri = Uri.parse('$root/$path');
    return (qp == null || qp.isEmpty) ? uri : uri.replace(queryParameters: qp);
  }

  static Map<String, dynamic> _parse(http.Response resp) {
    // Accept any 2xx success code
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      final loc = resp.headers['location'];
      final preview = resp.body.length > 200 ? resp.body.substring(0, 200) : resp.body;
      throw Exception(
          "HTTP error: ${resp.statusCode}"
              "${loc != null ? ' (Location: $loc)' : ''}"
              "${preview.isNotEmpty ? ' | Body: $preview' : ''}"
      );
    }
    try {
      return jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
    } on FormatException {
      final preview = resp.body.length > 200 ? resp.body.substring(0, 200) : resp.body;
      throw Exception("Non-JSON response: $preview");
    }
  }

  static List<Map<String, dynamic>> _extractList(Map<String, dynamic> json) {
    // Support { success:true, data:[...] } and legacy { fares:[...] }
    final raw = json['data'] ?? json['fares'];
    if (raw == null) return <Map<String, dynamic>>[];
    if (raw is! List) throw Exception('Unexpected list shape from server.');
    return raw
        .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  // ---- API methods ----

  /// Fetch fares. Optionally filter by [terminalId] and/or [destination].
  static Future<List<Map<String, dynamic>>> getFares({
    int? terminalId,
    String? destination,
  }) async {
    final qp = <String, String>{};
    if (terminalId != null) qp['terminalId'] = terminalId.toString();
    if (destination != null && destination.isNotEmpty) qp['destination'] = destination;

    final resp = await http.get(
      _u('get_fares.php', qp),
      headers: const {'Accept': 'application/json'},
    );
    final json = _parse(resp);

    if (json['success'] != true) {
      throw Exception(json['message'] ?? "Failed to load fares");
    }
    return _extractList(json);
  }

  /// Add a new fare.
  static Future<bool> addFare({
    required int terminalId,
    required String destination,
    required String category,
    required double fare,
  }) async {
    final resp = await http.post(
      _u('add_fare.php'),
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'terminalId': terminalId,
        'destination': destination,
        'category': category,
        'fare': fare,
      }),
    );
    final json = _parse(resp);
    return json['success'] == true;
  }

  /// Update fare.
  static Future<bool> updateFare({
    required int id,
    required String destination,
    required String category,
    required double fare,
  }) async {
    final resp = await http.post(
      _u('edit_fare.php'),
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'id': id,
        'fareId': id, // some backends use 'fareId'
        'destination': destination,
        'category': category,
        'fare': fare,
      }),
    );
    final json = _parse(resp);
    return json['success'] == true;
  }

  /// Delete fare.
  static Future<bool> deleteFare(int id) async {
    final resp = await http.post(
      _u('delete_fare.php'),
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'id': id, 'fareId': id}),
    );
    final json = _parse(resp);
    return json['success'] == true;
  }
}
