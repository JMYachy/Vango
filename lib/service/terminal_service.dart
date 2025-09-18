import 'dart:convert';
import 'package:http/http.dart' as http;

class TerminalService {
  static const String _baseUrl = "http://vangoph.com/api";

  /// Fetch all terminals
  static Future<List<Map<String, dynamic>>> getAllTerminals() async {
    final url = Uri.parse("$_baseUrl/get_all_terminals.php");
    try {
      final response = await http.get(
        url,
        headers: const {'Accept': 'application/json'},
      );

      if (response.statusCode != 200) {
        throw Exception("Server error: ${response.statusCode}");
      }

      Map<String, dynamic> data;
      try {
        data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      } on FormatException {
        final preview = response.body.length > 200
            ? response.body.substring(0, 200)
            : response.body;
        throw Exception("Non-JSON response from server: $preview");
      }

      if (data['success'] == true) {
        final list = (data['terminal'] ?? data['data']) as List<dynamic>? ?? const [];
        return list.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e)).toList();
      } else {
        throw Exception(data['message'] ?? "Failed to fetch terminals");
      }
    } catch (e) {
      throw Exception("Error fetching terminals: $e");
    }
  }

  /// Update terminal status (Active / Inactive)
  static Future<Map<String, dynamic>> updateTerminalStatus({
    required int terminalId,
    required String status,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$_baseUrl/update_terminal_status.php"),
        body: {
          "terminalId": terminalId.toString(),
          "status": status,
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        return {
          "success": false,
          "message": "HTTP error: ${response.statusCode}",
        };
      }
    } catch (e) {
      return {"success": false, "message": "Failed to update status: $e"};
    }
  }

  /// Fetch terminal by ID
  static Future<Map<String, dynamic>?> getTerminalById(int terminalId) async {
    final url = Uri.parse("$_baseUrl/get_terminal.php?terminalId=$terminalId");
    try {
      final response = await http.get(url, headers: const {'Accept': 'application/json'});
      if (response.statusCode != 200) {
        throw Exception("Failed to fetch terminal: ${response.statusCode}");
      }
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body is Map && body["success"] == true) {
        // Handle if terminal is a Map or a List
        if (body["terminal"] is Map) {
          return Map<String, dynamic>.from(body["terminal"]);
        } else if (body["terminal"] is List && (body["terminal"] as List).isNotEmpty) {
          return Map<String, dynamic>.from((body["terminal"] as List).first);
        }
      }
      return null;
    } catch (e) {
      throw Exception("Error fetching terminal by ID: $e");
    }
  }
}