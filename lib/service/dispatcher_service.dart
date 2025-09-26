import 'dart:convert';
import 'package:http/http.dart' as http;

class DispatcherService {
  static const String _baseUrl = "https://vangoph.com/api";

  /// ✅ Get all dispatchers
  static Future<List<Map<String, dynamic>>> getDispatchers() async {
    final url = Uri.parse("$_baseUrl/get_dispatchers.php");
    final response = await http.get(url, headers: {"Accept": "application/json"});

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data["success"] == true && data["dispatchers"] is List) {
        return List<Map<String, dynamic>>.from(data["dispatchers"]);
      } else {
        throw Exception(data["message"] ?? "No dispatchers found");
      }
    } else {
      throw Exception("HTTP error: ${response.statusCode}");
    }
  }

  /// ✅ Get dispatchers by terminal
  static Future<List<Map<String, dynamic>>> getDispatchersByTerminal(
      int terminalId) async {
    final url =
    Uri.parse("$_baseUrl/get_dispatchers_by_terminal.php?terminalId=$terminalId");
    final response =
    await http.get(url, headers: {"Accept": "application/json"});

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data["success"] == true && data["dispatchers"] is List) {
        return List<Map<String, dynamic>>.from(data["dispatchers"]);
      } else {
        throw Exception(data["message"] ?? "No dispatchers for this terminal");
      }
    } else {
      throw Exception("HTTP error: ${response.statusCode}");
    }
  }

  /// ✅ Add a dispatcher
  static Future<Map<String, dynamic>> addDispatcher(
      Map<String, dynamic> dispatcherData) async {
    final url = Uri.parse("$_baseUrl/add_dispatcher.php");
    final response = await http.post(
      url,
      body: dispatcherData,
      headers: {"Accept": "application/json"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      return {
        "success": false,
        "message": "HTTP error: ${response.statusCode}",
      };
    }
  }

  /// ✅ Update dispatcher status
  static Future<Map<String, dynamic>> updateDispatcherStatus({
    required int dispatcherId,
    required String status,
  }) async {
    final url = Uri.parse("$_baseUrl/update_dispatcher_status.php");
    final response = await http.post(
      url,
      body: {
        "dispatcherId": dispatcherId.toString(),
        "status": status,
      },
      headers: {"Accept": "application/json"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      return {
        "success": false,
        "message": "HTTP error: ${response.statusCode}",
      };
    }
  }

  /// ✅ Get terminals (for dropdown filter)
  static Future<List<Map<String, dynamic>>> getTerminals() async {
    final url = Uri.parse("$_baseUrl/get_terminals.php");
    final response =
    await http.get(url, headers: {"Accept": "application/json"});

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data["success"] == true && data["terminals"] is List) {
        return List<Map<String, dynamic>>.from(data["terminals"]);
      } else {
        throw Exception(data["message"] ?? "No terminals found");
      }
    } else {
      throw Exception("HTTP error: ${response.statusCode}");
    }
  }
}
