import 'dart:convert';
import 'package:http/http.dart' as http;

class ManageDispatchService {
  static const String baseUrl = "https://vangoph.com/api";

  /// ✅ Fetch dispatches by terminal + date
  static Future<List<Map<String, dynamic>>> getDispatchesByTerminalAndDate(
      int terminalId, String date) async {
    final url = Uri.parse("$baseUrl/get_dispatch_records.php");

    final response = await http.post(url, body: {
      "terminalId": terminalId.toString(),
      "date": date,
    });

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data["success"] == true && data["dispatchRecords"] is List) {
        return List<Map<String, dynamic>>.from(data["dispatchRecords"]);
      } else {
        throw Exception(data["message"] ?? "No dispatch data found");
      }
    } else {
      throw Exception("Server error: ${response.statusCode}");
    }
  }

  /// ✅ Fetch cargo by terminal + date
  static Future<List<Map<String, dynamic>>> getCargoByTerminalAndDate(
      int terminalId, String date) async {
    final url = Uri.parse("$baseUrl/get_cargo_records.php");

    final response = await http.post(url, body: {
      "terminalId": terminalId.toString(),
      "date": date,
    });

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data["success"] == true && data["cargo"] is List) {
        return List<Map<String, dynamic>>.from(data["cargo"]);
      } else {
        throw Exception(data["message"] ?? "No cargo data found");
      }
    } else {
      throw Exception("Server error: ${response.statusCode}");
    }
  }
}
