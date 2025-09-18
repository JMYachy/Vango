import 'dart:convert';
import 'package:http/http.dart' as http;

class DispatchRecordService {
  // Change this to your actual server IP/domain
  static const String _baseUrl = "http://vangoph.com/api/get_dispatch_records.php";

  /// Fetch dispatch records by terminalId
  static Future<List<Map<String, dynamic>>> getDispatchRecords(int terminalId) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        body: {
          "terminalId": terminalId.toString(),
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["success"] == true) {
          // Return as list of maps
          return List<Map<String, dynamic>>.from(data["dispatchRecords"]);
        } else {
          throw Exception(data["message"] ?? "No dispatch records found");
        }
      } else {
        throw Exception("HTTP error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Failed to fetch dispatch records: $e");
    }
  }
}
