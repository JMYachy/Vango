import 'dart:convert';
import 'package:http/http.dart' as http;

class DispatcherTerminalService {
  // ✅ Update this to your actual server path
  static const String _baseUrl = "http://vangoph.com/api/get_dispatcher_terminal.php";

  /// Fetch terminal details for a given dispatcher username
  static Future<Map<String, dynamic>> getTerminalDetails(String username) async {
    try {
      final response = await http.get(Uri.parse("$_baseUrl?username=$username"));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['success'] == true && data['terminal'] != null) {
          return {
            "success": true,
            "terminal": data['terminal'],
          };
        } else {
          return {
            "success": false,
            "message": data['message'] ?? "No terminal found for this dispatcher",
          };
        }
      } else {
        return {
          "success": false,
          "message": "HTTP error: ${response.statusCode}",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Failed to fetch terminal details: $e",
      };
    }
  }
}
