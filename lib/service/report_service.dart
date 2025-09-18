import 'dart:convert';
import 'package:http/http.dart' as http;

class ReportService {
  static const String baseUrl = "http://vangoph.com/api/get_reports.php";
  // Change YOUR_SERVER_IP to your XAMPP/WAMP server IP and "vango" to your folder name

  /// Fetch all reports (cargo, dispatch, rental) from server
  static Future<Map<String, dynamic>> getReports() async {
    final url = Uri.parse("$baseUrl/get_reports.php");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data['reports'] ?? {};
        } else {
          throw Exception(data['error'] ?? "Unknown error occurred");
        }
      } else {
        throw Exception("Failed to load reports: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching reports: $e");
    }
  }
}
