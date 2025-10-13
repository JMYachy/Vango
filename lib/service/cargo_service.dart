import 'dart:convert';
import 'package:http/http.dart' as http;

class CargoService {
  static const String baseUrl = "https://vangoph.com/api";

  /// ✅ Get all terminals (used by ViewCargoRecordPage dropdown)
  static Future<List<Map<String, dynamic>>> getTerminals() async {
    final url = Uri.parse("$baseUrl/get_terminals.php");

    try {
      final response = await http.get(url, headers: {"Accept": "application/json"});

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));

        if (data['success'] == true) {
          final list = data['terminals'] ?? data['terminal'] ?? data['data'] ?? [];
          return List<Map<String, dynamic>>.from(list);
        } else {
          throw Exception(data['message'] ?? "Failed to fetch terminals");
        }
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching terminals: $e");
    }
  }

  /// ✅ Get all cargo for a terminal (without date filter)
  static Future<List<Map<String, dynamic>>> getCargoByTerminal(int terminalId) async {
    final url = Uri.parse("$baseUrl/get_cargo_records.php");

    try {
      final response = await http.post(
        url,
        headers: {"Accept": "application/json"},
        body: {"terminalId": terminalId.toString()},
      );

      final data = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && data["success"] == true) {
        final list = data["cargo"] ?? [];
        return List<Map<String, dynamic>>.from(list);
      } else {
        throw Exception(data["message"] ?? "Server error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching cargo: $e");
    }
  }

  /// ✅ Get cargo filtered by terminal and date (YYYY-MM-DD)
  static Future<List<Map<String, dynamic>>> getCargoByTerminalAndDate({
    required int terminalId,
    required String date,
  }) async {
    final url = Uri.parse("$baseUrl/get_cargo_records.php");

    try {
      final response = await http.post(
        url,
        headers: {"Accept": "application/json"},
        body: {
          "terminalId": terminalId.toString(),
          "date": date,
        },
      );

      final data = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && data["success"] == true && data["cargo"] is List) {
        return List<Map<String, dynamic>>.from(data["cargo"]);
      } else {
        throw Exception(data["message"] ?? "Server error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching cargo by terminal and date: $e");
    }
  }

  /// ✅ Get cargo by driver name (for driver dashboard)
  static Future<List<Map<String, dynamic>>> getCargoByDriver(String driverFullName) async {
    final url = Uri.parse(
      "$baseUrl/get_cargo_by_driver.php?driverFullName=${Uri.encodeComponent(driverFullName)}",
    );

    try {
      final response = await http.get(url, headers: {"Accept": "application/json"});
      final data = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && data["success"] == true) {
        final list = data["cargo"] ?? [];
        return List<Map<String, dynamic>>.from(list);
      } else {
        throw Exception(data["message"] ?? "Server error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching cargo by driver: $e");
    }
  }
}
