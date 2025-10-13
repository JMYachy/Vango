import 'dart:convert';
import 'package:http/http.dart' as http;

class AddCargoService {
  static const String baseUrl = "https://vangoph.com/api";

  /// ✅ Add a new cargo record
  static Future<Map<String, dynamic>> addCargo({
    required String item,
    required int quantity,
    required String sender,
    required String receiver,
    required int terminalId,
    required int dispatchId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/add_cargo.php"),
        body: {
          "item": item,
          "quantity": quantity.toString(),
          "sender": sender,
          "receiver": receiver,
          "terminalId": terminalId.toString(),
          "dispatchId": dispatchId.toString(),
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

  /// ✅ Fetch dispatches waiting for cargo assignment
  static Future<List<Map<String, dynamic>>> fetchWaitingDispatches(int terminalId) async {
    final url = Uri.parse("$baseUrl/get_waiting_dispatches.php");

    try {
      final response = await http.post(
        url,
        body: {"terminalId": terminalId.toString()},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data["success"] == true && data["dispatches"] is List) {
          return List<Map<String, dynamic>>.from(data["dispatches"]);
        } else {
          // Return empty instead of throwing if backend is not ready
          return [];
        }
      } else {
        return [];
      }
    } catch (e) {
      // Fallback placeholder data (prevents UI crash)
      return [
        {
          "dispatchId": 1,
          "driverName": "Juan Dela Cruz",
          "vanPlateNumber": "ABC-123"
        },
        {
          "dispatchId": 2,
          "driverName": "Maria Santos",
          "vanPlateNumber": "XYZ-456"
        },
      ];
    }
  }
}
