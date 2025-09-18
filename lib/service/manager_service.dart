// lib/service/manager_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class ManagerService {
  // If Apache runs on 8080, use: "http://10.0.2.2:8080/api/get_managers.php"
  static const String _endpoint = "http://vangoph.com/api/get_managers.php";

  static Future<List<Map<String, dynamic>>> getManagers() async {
    try {
      final resp = await http.get(
        Uri.parse(_endpoint),
        headers: const {'Accept': 'application/json'},
      );

      if (resp.statusCode != 200) {
        throw Exception("HTTP ${resp.statusCode}");
      }

      late final Map<String, dynamic> data;
      try {
        data = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      } on FormatException {
        final preview = resp.body.length > 200 ? resp.body.substring(0, 200) : resp.body;
        throw Exception("Non-JSON response: $preview");
      }

      if (data["success"] == true && data["managers"] is List) {
        return List<Map<String, dynamic>>.from(data["managers"]);
      } else {
        throw Exception(data["error"] ?? "Failed to fetch managers.");
      }
    } catch (e) {
      throw Exception("Error fetching managers: $e");
    }
  }
}
