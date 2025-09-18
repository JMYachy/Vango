import 'dart:convert';
import 'package:http/http.dart' as http;

class RentalService {
  // Change to your actual server API folder
  static const String baseUrl = "http://vangoph.com/api";

  /// Add a new rental request
  static Future<Map<String, dynamic>> addRental({
    required int commuterId,
    required String customerContact,
    required String destination,
    required int quantity,
    required String dateNeed,
    required int days,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/add_rental.php"),
        body: {
          'commuterId': commuterId.toString(),
          'customerContact': customerContact,
          'destination': destination,
          'quantity': quantity.toString(),
          'dateNeed': dateNeed,
          'days': days.toString(),
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          "success": false,
          "message": "Server error: ${response.statusCode}"
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Connection error: $e"
      };
    }
  }

  /// Fetch rentals for a specific commuterId
  static Future<List<Map<String, dynamic>>> getRentalsByCommuter(int commuterId) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/get_rentals_by_commuter.php?commuterId=$commuterId"),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true && data['rentals'] != null) {
          return List<Map<String, dynamic>>.from(data['rentals']);
        } else {
          throw Exception(data['message'] ?? "Failed to fetch rentals");
        }
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching rentals: $e");
    }
  }
}
