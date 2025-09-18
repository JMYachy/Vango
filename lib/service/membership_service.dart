import 'dart:convert';
import 'package:http/http.dart' as http;

class MembershipService {
  static const String _baseUrl = "http://vangoph.com/api";
  // ⚠️ Replace with your LAN IP when testing on real device

  /// Fetch all pending membership requests
  static Future<List<Map<String, dynamic>>> getMembershipRequests() async {
    try {
      final response =
      await http.get(Uri.parse("$_baseUrl/get_membership_requests.php"));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['requests']);
        } else {
          throw Exception(data['error'] ?? "Unknown server error");
        }
      } else {
        throw Exception("HTTP error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Failed to load requests: $e");
    }
  }

  /// Approve/Deny membership request
  static Future<bool> handleMembershipRequest({
    required int requestId,
    required bool isApproved,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$_baseUrl/handle_membership_request.php"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "id": requestId,
          "action": isApproved ? "approve" : "deny",
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] == true;
      } else {
        throw Exception("HTTP error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Failed to process request: $e");
    }
  }
}
