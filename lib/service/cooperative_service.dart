import 'dart:convert';
import 'package:http/http.dart' as http;

class CooperativeService {
  static const String addUrl = "http://vangoph.com/api/add_cooperative.php";
  static const String getUrl = "http://vangoph.com/api/get_cooperatives.php";

  /// ✅ Add a new cooperative
  static Future<Map<String, dynamic>> addCooperative({
    required String name,
    required String address,
    String status = "Active", // default status
  }) async {
    final r = await http.post(
      Uri.parse(addUrl),
      body: {
        'name': name,
        'address': address,
        'status': status,
      },
    );

    if (r.statusCode != 200) {
      throw Exception("Server error: ${r.statusCode}");
    }

    final data = jsonDecode(r.body);
    return {
      "success": data["success"] ?? false,
      "message": data["message"] ?? "Unknown response",
    };
  }

  /// ✅ Get all cooperatives
  static Future<List<Map<String, dynamic>>> getCooperatives() async {
    final r = await http.get(Uri.parse(getUrl));

    if (r.statusCode != 200) {
      throw Exception("Failed to connect: ${r.statusCode}");
    }

    final data = jsonDecode(r.body);
    if (data["success"] == true && data["cooperatives"] is List) {
      return (data["cooperatives"] as List).map<Map<String, dynamic>>((e) {
        return {
          "cooperativeId": int.tryParse(e["cooperativeId"].toString()) ?? 0,
          "name": e["name"] ?? e["cooperativeName"] ?? "",
          "address": e["address"] ?? "N/A",
          "status": e["status"] ?? "Unknown",
        };
      }).toList();
    }

    throw Exception(data["message"] ?? "Failed to load cooperatives");
  }

  /// ✅ Get cooperatives by terminalId
  static Future<List<Map<String, dynamic>>> getCooperativesByTerminal(
      int terminalId) async {
    final r = await http.get(Uri.parse("$getUrl?terminalId=$terminalId"));

    if (r.statusCode != 200) {
      throw Exception("Failed to connect: ${r.statusCode}");
    }

    final data = jsonDecode(r.body);
    if (data["success"] == true && data["cooperatives"] is List) {
      return (data["cooperatives"] as List).map<Map<String, dynamic>>((e) {
        return {
          "cooperativeId": int.tryParse(e["cooperativeId"].toString()) ?? 0,
          "name": e["name"] ?? e["cooperativeName"] ?? "",
          "address": e["address"] ?? "N/A",
          "status": e["status"] ?? "Unknown",
        };
      }).toList();
    }

    throw Exception(data["message"] ?? "Failed to load cooperatives");
  }

  /// ✅ Alias so UI can call `fetchCooperatives()` too
  static Future<List<Map<String, dynamic>>> fetchCooperatives() async {
    return getCooperatives();
  }
}
