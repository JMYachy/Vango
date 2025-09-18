import 'dart:convert';
import 'package:http/http.dart' as http;

class CargoService {
  // Base URL (update with your actual server path)
  static const String baseUrl = "http://vangoph.com/api";

  /// ✅ Get all terminals
  static Future<List<Map<String, dynamic>>> getTerminals() async {
    final url = Uri.parse("$baseUrl/get_terminals.php");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final body = utf8.decode(response.bodyBytes);
        final data = jsonDecode(body);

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

  /// ✅ Get cargo records by terminal ID
  static Future<List<Map<String, dynamic>>> getCargoByTerminal(int terminalId) async {
    final url = Uri.parse("$baseUrl/get_cargo_by_terminal.php?terminalId=$terminalId");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final body = utf8.decode(response.bodyBytes);
        final data = jsonDecode(body);

        if (data['success'] == true) {
          final list = data['cargo'] ?? [];
          return List<Map<String, dynamic>>.from(list);
        } else {
          throw Exception(data['message'] ?? "No cargo records found");
        }
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching cargo: $e");
    }
  }

  /// ✅ Get cargo records by driver full name
  static Future<List<Map<String, dynamic>>> getCargoByDriver(String driverFullName) async {
    final url = Uri.parse(
        "$baseUrl/get_cargo_by_driver.php?driverFullName=${Uri.encodeComponent(driverFullName)}");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final body = utf8.decode(response.bodyBytes);
        final data = jsonDecode(body);

        if (data['success'] == true) {
          final list = data['cargo'] ?? [];
          return List<Map<String, dynamic>>.from(list);
        } else {
          throw Exception(data['message'] ?? "No cargo records found");
        }
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching cargo by driver: $e");
    }
  }
}
