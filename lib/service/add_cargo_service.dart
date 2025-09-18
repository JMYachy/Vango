import 'dart:convert';
import 'package:http/http.dart' as http;

class AddCargoService {
  static const String addCargoUrl = "http://vangoph.com/api/add_cargo.php";

  /// Add cargo record to the server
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
        Uri.parse(addCargoUrl),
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
        "message": "Error adding cargo: $e",
      };
    }
  }
}
