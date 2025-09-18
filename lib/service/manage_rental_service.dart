import 'dart:convert';
import 'package:http/http.dart' as http;

class ManageRentalService {
  // Change to your actual server API folder
  static const String baseUrl = "http://vangoph.com/api";

  /// Fetch all pending rentals
  static Future<List<Map<String, dynamic>>> getPendingRentals() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/get_pending_rentals.php"),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return List<Map<String, dynamic>>.from(data['data']);
        } else {
          throw Exception(data['message'] ?? "No rentals found");
        }
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching rentals: $e");
    }
  }

  /// Accept a rental
  static Future<Map<String, dynamic>> acceptRental(int rentalId) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/accept_rental.php"),
        body: {
          "rentalId": rentalId.toString(),
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "success": false,
          "message": "Server error: ${response.statusCode}",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Connection error: $e",
      };
    }
  }
}
