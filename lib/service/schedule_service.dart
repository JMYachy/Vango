import 'dart:convert';
import 'package:http/http.dart' as http;

class ScheduleService {
  // Change this to match your server
  static const String baseUrl = "http://vangoph.com/api";

  /// Get schedules for a terminal (only today's date)
  static Future<List<Map<String, dynamic>>> getSchedulesByTerminal(
      String terminalName) async {
    final url = Uri.parse(
        "$baseUrl/get_schedule_by_terminal.php?terminalName=$terminalName");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true && data['schedules'] != null) {
          return List<Map<String, dynamic>>.from(data['schedules']);
        } else {
          throw Exception(data['message'] ?? "No schedules found.");
        }
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching schedules: $e");
    }
  }
}
