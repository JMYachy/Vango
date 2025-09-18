import 'dart:convert';
import 'package:http/http.dart' as http;

class TripRecordsService {
  // Change this to your actual server location (API folder path)
  static const String baseUrl = "http://vangoph.com/get_trip_records.php";

  /// Fetch trip records for a driver
  static Future<List<Map<String, dynamic>>> getTripRecords(String driverFullName) async {
    final url = Uri.parse("$baseUrl/get_trip_records.php?driverFullName=${Uri.encodeComponent(driverFullName)}");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true && data['tripRecords'] != null) {
          return List<Map<String, dynamic>>.from(data['tripRecords']);
        } else {
          throw Exception(data['message'] ?? "No trip records found");
        }
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching trip records: $e");
    }
  }
}
