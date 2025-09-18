import 'dart:convert';
import 'package:http/http.dart' as http;

class CargoRecordService {
  // Change this to your actual server path
  static const String baseUrl = "http://vangoph.com/api/get_cargo_records.php";

  /// Fetch cargo records for a terminal
  static Future<Map<String, dynamic>> getCargoRecords(int terminalId) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        body: {
          "terminalId": terminalId.toString(),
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
