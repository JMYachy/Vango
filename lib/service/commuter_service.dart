import 'dart:convert';
import 'package:http/http.dart' as http;

class CommuterService {
  // Base URL should point only to folder, not directly to PHP file
  static const String _baseUrl = 'http://vangoph.com/api';

  /// Fetch list of commuters
  static Future<List<Map<String, dynamic>>> getCommuters() async {
    try {
      final response = await http.get(Uri.parse("$_baseUrl/get_commuters.php"));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data["success"] == true && data["commuters"] != null) {
          return List<Map<String, dynamic>>.from(data["commuters"]);
        } else {
          throw Exception(data["message"] ?? "Unknown error from API");
        }
      } else {
        throw Exception("Failed to load commuters. HTTP ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching commuters: $e");
    }
  }
}
