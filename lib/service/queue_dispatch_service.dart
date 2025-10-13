import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class QueueDispatchService {
  static const String baseUrl = "https://vangoph.com/api";

  static Future<Map<String, dynamic>> queueDispatch({
    required int dispatcherId,
    required int terminalId,
    required String driverName,
    required String vanPlate,
    required String cooperativeName,
    required String destination,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/queue_dispatch.php"),
        body: {
          "dispatcherId": dispatcherId.toString(),
          "terminalId": terminalId.toString(),
          "driverName": driverName,
          "vanPlate": vanPlate,
          "cooperativeName": cooperativeName,
          "destination": destination,
        },
      );
      if (kDebugMode) print("queueDispatch -> ${response.statusCode} ${response.body}");
      if (response.statusCode == 200) return jsonDecode(response.body);
      return {"success": false, "message": "Server error: ${response.statusCode}"};
    } catch (e) {
      return {"success": false, "message": "Connection error: $e"};
    }
  }

  static Future<List<String>> fetchDrivers(int terminalId) async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/get_drivers_by_terminal.php?terminalId=$terminalId"));
      if (kDebugMode) print("fetchDrivers -> ${res.statusCode} ${res.body}");
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data["success"] == true && data["drivers"] is List) {
          return List<String>.from(data["drivers"].map((d) => d["driverName"].toString()));
        }
      }
    } catch (e) {
      if (kDebugMode) print("fetchDrivers error: $e");
    }
    return [];
  }

  static Future<List<String>> fetchVansByDriver(String driverName) async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/get_vans_by_driver.php?driverName=${Uri.encodeComponent(driverName)}"));
      if (kDebugMode) print("fetchVansByDriver -> ${res.statusCode} ${res.body}");
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data["success"] == true && data["vans"] is List) {
          return List<String>.from(data["vans"].map((v) => v["plateNum"].toString()));
        }
      }
    } catch (e) {
      if (kDebugMode) print("fetchVansByDriver error: $e");
    }
    return [];
  }

  /// Cooperatives by dispatcher (fallback to terminal if needed)
  static Future<List<String>> fetchCooperatives({
    required int dispatcherId,
    required int terminalId,
  }) async {
    try {
      // 1) try by dispatcherId
      final url1 = Uri.parse("$baseUrl/get_cooperatives.php?dispatcherId=$dispatcherId");
      var res = await http.get(url1);
      if (kDebugMode) print("fetchCoops(disp) -> ${res.statusCode} ${res.body}");
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data["success"] == true && data["cooperatives"] is List && (data["cooperatives"] as List).isNotEmpty) {
          final list = data["cooperatives"];
          return List<String>.from(list.map((c) => (c is Map) ? c["name"].toString() : c.toString()));
        }
      }
      // 2) fallback by terminalId
      final url2 = Uri.parse("$baseUrl/get_cooperatives.php?terminalId=$terminalId");
      res = await http.get(url2);
      if (kDebugMode) print("fetchCoops(term) -> ${res.statusCode} ${res.body}");
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data["success"] == true && data["cooperatives"] is List) {
          final list = data["cooperatives"];
          return List<String>.from(list.map((c) => (c is Map) ? c["name"].toString() : c.toString()));
        }
      }
    } catch (e) {
      if (kDebugMode) print("fetchCooperatives error: $e");
    }
    return [];
  }

  /// Destinations by dispatcher (fallback to terminal if needed)
  static Future<List<String>> fetchDestinations({
    required int dispatcherId,
    required int terminalId,
  }) async {
    try {
      // 1) try by dispatcherId
      final url1 = Uri.parse("$baseUrl/get_destinations.php?dispatcherId=$dispatcherId");
      var res = await http.get(url1);
      if (kDebugMode) print("fetchDest(disp) -> ${res.statusCode} ${res.body}");
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data["success"] == true && data["destinations"] is List && (data["destinations"] as List).isNotEmpty) {
          final list = data["destinations"];
          return List<String>.from(list.map((d) => (d is Map) ? d["destination"].toString() : d.toString()));
        }
      }
      // 2) fallback by terminalId
      final url2 = Uri.parse("$baseUrl/get_destinations.php?terminalId=$terminalId");
      res = await http.get(url2);
      if (kDebugMode) print("fetchDest(term) -> ${res.statusCode} ${res.body}");
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data["success"] == true && data["destinations"] is List) {
          final list = data["destinations"];
          return List<String>.from(list.map((d) => (d is Map) ? d["destination"].toString() : d.toString()));
        }
      }
    } catch (e) {
      if (kDebugMode) print("fetchDestinations error: $e");
    }
    return [];
  }
}
