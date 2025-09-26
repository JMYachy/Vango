import 'dart:convert';
import 'package:http/http.dart' as http;

class OwnerService {
  static const String _baseUrl = "https://vangoph.com/api/";

  // Get all owners
  static Future<List<Map<String, dynamic>>> getOwners() async {
    try {
      final resp = await http.get(
        Uri.parse("${_baseUrl}get_owners.php"),
        headers: const {"Accept": "application/json"},
      );
      if (resp.statusCode != 200) {
        throw Exception("Server error ${resp.statusCode}");
      }
      final data = jsonDecode(resp.body);
      if (data["success"] == true && data["owners"] is List) {
        return List<Map<String, dynamic>>.from(data["owners"]);
      } else {
        throw Exception(data["message"] ?? "Failed to fetch owners");
      }
    } catch (e) {
      rethrow;
    }
  }

  // Get owners by terminal
  static Future<List<Map<String, dynamic>>> getOwnersByTerminal(int terminalId) async {
    try {
      final resp = await http.get(
        Uri.parse("${_baseUrl}get_owners_by_terminal.php?terminalId=$terminalId"),
        headers: const {"Accept": "application/json"},
      );
      if (resp.statusCode != 200) {
        throw Exception("Server error ${resp.statusCode}");
      }
      final data = jsonDecode(resp.body);
      if (data["success"] == true && data["owners"] is List) {
        return List<Map<String, dynamic>>.from(data["owners"]);
      } else {
        throw Exception(data["message"] ?? "Failed to fetch owners");
      }
    } catch (e) {
      rethrow;
    }
  }

  // Get terminals (reuse same endpoint as managers)
  static Future<List<Map<String, dynamic>>> getTerminals() async {
    try {
      final resp = await http.get(
        Uri.parse("${_baseUrl}get_terminals.php"),
        headers: const {"Accept": "application/json"},
      );
      if (resp.statusCode != 200) {
        throw Exception("Server error ${resp.statusCode}");
      }
      final data = jsonDecode(resp.body);
      if (data["success"] == true && data["terminals"] is List) {
        return List<Map<String, dynamic>>.from(data["terminals"]);
      } else {
        throw Exception(data["message"] ?? "Failed to fetch terminals");
      }
    } catch (e) {
      rethrow;
    }
  }
}
