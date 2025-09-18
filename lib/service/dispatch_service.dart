import 'dart:convert';
import 'package:http/http.dart' as http;

class DispatchService {
  // ✅ Correct API endpoint (use HTTPS and correct filename)
  static const String updateUrl = "https://vangoph.com/api/update_dispatch.php";
  static const String getRecordsUrl = "https://vangoph.com/api/get_dispatches_by_terminal.php";

  /// Update dispatch info
  static Future<Map<String, dynamic>> updateDispatch({
    required int dispatchId,
    required String departure,
    required int maleQuantity,
    required int femaleQuantity,
    required String ticketNum,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(updateUrl),
        body: {
          "dispatchId": dispatchId.toString(),
          "departure": departure,
          "maleQuantity": maleQuantity.toString(),
          "femaleQuantity": femaleQuantity.toString(),
          "ticketNum": ticketNum,
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {"success": false, "message": "Server error: ${response.statusCode}"};
      }
    } catch (e) {
      return {"success": false, "message": "Connection error: $e"};
    }
  }

  /// Fetch dispatch records by terminalId
  static Future<List<Map<String, dynamic>>> getDispatchRecords(int terminalId) async {
    try {
      final response = await http.post(
        Uri.parse(getRecordsUrl),
        body: {"terminalId": terminalId.toString()},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["success"] == true && data["dispatches"] is List) {
          return List<Map<String, dynamic>>.from(data["dispatches"]);
        } else {
          throw Exception(data["message"] ?? "No records found");
        }
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Connection error: $e");
    }
  }
}
