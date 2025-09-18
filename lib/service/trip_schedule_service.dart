import 'dart:convert';
import 'package:http/http.dart' as http;

class TripScheduleService {
  // Change this to your actual server URL
  static const String apiUrl = "http://vangoph.com/api/get_trip_schedules.php";

  /// Fetch trip schedules for today
  static Future<List<Map<String, dynamic>>> getTripSchedules() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));

      // Debugging: print raw response
      print("Trip Schedules Response: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['success'] == true && data['tripSchedules'] != null) {
          return List<Map<String, dynamic>>.from(data['tripSchedules']);
        } else {
          throw Exception(data['message'] ?? "Failed to fetch trip schedules");
        }
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching trip schedules: $e");
    }
  }
}
