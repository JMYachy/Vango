import 'dart:convert';
import 'package:http/http.dart' as http;

class DispatchService {
  // ✅ Base URL
  static const String baseUrl = "https://vangoph.com/api";

  /// ✅ Update a dispatch record (departure, ticket, quantities)
  static Future<Map<String, dynamic>> updateDispatch({
    required int dispatchId,
    required String departure,
    required int maleQuantity,
    required int femaleQuantity,
    required String ticketNum,
  }) async {
    final url = Uri.parse("$baseUrl/update_dispatch.php");

    try {
      final response = await http.post(
        url,
        body: {
          "dispatchId": dispatchId.toString(),
          "departure": departure,
          "maleQuantity": maleQuantity.toString(),
          "femaleQuantity": femaleQuantity.toString(),
          "ticketNum": ticketNum,
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data is Map<String, dynamic>
            ? data
            : {"success": false, "message": "Invalid server response"};
      } else {
        return {
          "success": false,
          "message": "Server error: ${response.statusCode}",
        };
      }
    } catch (e) {
      return {"success": false, "message": "Connection error: $e"};
    }
  }

  /// ✅ Fetch all dispatch records by terminalId
  static Future<List<Map<String, dynamic>>> getDispatchRecords(
      int terminalId) async {
    final url = Uri.parse("$baseUrl/get_dispatch_records.php");

    try {
      final response = await http.post(
        url,
        body: {"terminalId": terminalId.toString()},
        headers: const {"Accept": "application/json"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));

        if (data is Map &&
            data["success"] == true &&
            data["dispatchRecords"] is List) {
          return List<Map<String, dynamic>>.from(data["dispatchRecords"]);
        } else {
          throw Exception(data["message"] ?? "Invalid data");
        }
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching dispatch records: $e");
    }
  }
}
