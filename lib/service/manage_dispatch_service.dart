import 'dart:convert';
import 'package:http/http.dart' as http;

class ManageDispatchService {
  static const String baseUrl = "http://vangoph.com/api/get_dispatches_by_terminal.php";

  /// Fetch dispatch records by terminal name
  static Future<List<Map<String, dynamic>>> getDispatchesByTerminal(String terminalName) async {
    try {
      final response = await http.get(Uri.parse("$baseUrl?terminalName=$terminalName"));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true && data['dispatches'] != null) {
          return List<Map<String, dynamic>>.from(data['dispatches']);
        } else {
          throw Exception(data['error'] ?? "No dispatch records found");
        }
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching dispatches: $e");
    }
  }
}
