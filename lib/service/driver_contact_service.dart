import 'dart:convert';
import 'package:http/http.dart' as http;

class DriverContactService {
  // Change this URL to match your server and script name
  static const String apiUrl = "http://vangoph.com/api/get_driver_contacts.php";

  /// Fetch drivers with their van, cooperative, and terminal details
  static Future<List<Map<String, dynamic>>> fetchDriverContacts() async {
    final url = Uri.parse(apiUrl);

    try {
      final response = await http.get(url);

      // Debugging: print raw server response
      print("Driver contacts raw response: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true && data['drivers'] != null) {
          return List<Map<String, dynamic>>.from(data['drivers']);
        } else {
          throw Exception(data['message'] ?? "Failed to fetch driver contacts");
        }
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching driver contacts: $e");
    }
  }
}
