import 'dart:convert';
import 'package:http/http.dart' as http;

class ManagerService {
  static const String _baseUrl = "https://vangoph.com/api/";

  // Add Manager
  static Future<Map<String, dynamic>> addManager(Map<String, dynamic> managerData) async {
    try {
      final resp = await http.post(
        Uri.parse("$_baseUrl/add_manager.php"),
        headers: {"Accept": "application/json"},
        body: managerData,
      );
      if (resp.statusCode != 200) {
        return {"success": false, "message": "Server error ${resp.statusCode}"};
      }
      return jsonDecode(resp.body);
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  // Get ALL Managers
  static Future<List<Map<String, dynamic>>> getManagers() async {
    try {
      final resp = await http.get(
        Uri.parse("$_baseUrl/get_managers.php"),
        headers: {"Accept": "application/json"},
      );
      if (resp.statusCode != 200) {
        throw Exception("Server error ${resp.statusCode}");
      }
      final data = jsonDecode(resp.body);
      if (data['success'] == true && data['managers'] is List) {
        return List<Map<String, dynamic>>.from(data['managers']);
      } else {
        throw Exception(data['message'] ?? 'Failed to load managers');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Get Managers by Terminal
  static Future<List<Map<String, dynamic>>> getManagersByTerminal(int terminalId) async {
    try {
      final resp = await http.get(
        Uri.parse("$_baseUrl/get_managers_by_terminal.php?terminalId=$terminalId"),
        headers: {"Accept": "application/json"},
      );
      if (resp.statusCode != 200) {
        throw Exception("Server error ${resp.statusCode}");
      }
      final data = jsonDecode(resp.body);
      if (data['success'] == true && data['managers'] is List) {
        return List<Map<String, dynamic>>.from(data['managers']);
      } else {
        throw Exception(data['message'] ?? 'Failed to load managers');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Update Manager Status
  static Future<Map<String, dynamic>> updateManagerStatus({
    required int managerId,
    required String status,
  }) async {
    try {
      final resp = await http.post(
        Uri.parse("$_baseUrl/update_manager_status.php"),
        headers: {"Accept": "application/json"},
        body: {"managerId": managerId.toString(), "status": status},
      );
      if (resp.statusCode != 200) {
        return {"success": false, "message": "Server error ${resp.statusCode}"};
      }
      return jsonDecode(resp.body);
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  // ✅ Get Terminals
  static Future<List<Map<String, dynamic>>> getTerminals() async {
    try {
      final resp = await http.get(
        Uri.parse("$_baseUrl/get_terminals.php"),
        headers: {"Accept": "application/json"},
      );
      if (resp.statusCode != 200) {
        throw Exception("Server error ${resp.statusCode}");
      }
      final data = jsonDecode(resp.body);
      if (data['success'] == true && data['terminals'] is List) {
        return List<Map<String, dynamic>>.from(data['terminals']);
      } else {
        throw Exception(data['message'] ?? 'Failed to load terminals');
      }
    } catch (e) {
      rethrow;
    }
  }
}
