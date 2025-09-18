import 'dart:convert';
import 'package:http/http.dart' as http;

class TerminalScheduleService {
  static const String baseUrl = "http://vangoph.com/api/get_active_terminals.php";

  /// Fetches the list of active terminals
  static Future<List<Map<String, dynamic>>> getActiveTerminals() async {
    final response = await http.get(Uri.parse("$baseUrl/get_active_terminals.php"));

    if (response.statusCode == 200) {
      try {
        final List data = json.decode(response.body);
        return data.map((e) => Map<String, dynamic>.from(e)).toList();
      } catch (e) {
        throw Exception("Invalid JSON format: $e");
      }
    } else {
      throw Exception("Failed to load terminals");
    }
  }

  /// Fetches the schedule for a given terminal name
  static Future<List<Map<String, dynamic>>> getTerminalSchedule(String terminalName) async {
    final response = await http.post(
      Uri.parse("$baseUrl/get_terminal_schedule.php"),
      headers: {"Content-Type": "application/json"},
      body: json.encode({"terminalName": terminalName}),
    );

    if (response.statusCode == 200) {
      try {
        final List data = json.decode(response.body);
        return data.map((e) => Map<String, dynamic>.from(e)).toList();
      } catch (e) {
        throw Exception("Invalid JSON format: $e");
      }
    } else {
      throw Exception("Failed to load terminal schedule");
    }
  }
}
