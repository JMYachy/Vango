// lib/service/queue_dispatch_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class QueueDispatchService {
  static const String baseUrl = "http://vangoph.com/api/queue_dispatch.php";

  static Future<Map<String, dynamic>> queueDispatch({
    required int terminalId,
    required String driverName,
    required String vanPlate,
    required String cooperativeName,
    required String destination,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        body: {
          "terminalId": terminalId.toString(),
          "driverName": driverName,
          "vanPlate": vanPlate,
          "cooperativeName": cooperativeName,
          "destination": destination,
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

  static Future<List<String>> fetchDrivers(int terminalId) async {
    final response = await http.get(Uri.parse('$baseUrl?action=drivers&terminalId=$terminalId'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<String>.from(data['drivers'] ?? []);
    }
    return [];
  }

  static Future<List<String>> fetchVans(int terminalId) async {
    final response = await http.get(Uri.parse('$baseUrl?action=vans&terminalId=$terminalId'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<String>.from(data['vans'] ?? []);
    }
    return [];
  }

  static Future<List<String>> fetchCooperatives() async {
    final response = await http.get(Uri.parse('$baseUrl?action=cooperatives'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<String>.from(data['cooperatives'] ?? []);
    }
    return [];
  }

  static Future<List<String>> fetchDestinations(int terminalId) async {
    final response = await http.get(Uri.parse('$baseUrl?action=destinations&terminalId=$terminalId'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<String>.from(data['destinations'] ?? []);
    }
    return [];
  }
}