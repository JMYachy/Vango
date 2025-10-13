import 'dart:convert';
import 'package:http/http.dart' as http;

class TerminalRequestsService {
  final String baseUrl;

  TerminalRequestsService({this.baseUrl = "https://vangoph.com/api"});

  /// Fetch terminal requests filtered by status: "pending", "accepted", "denied"
  Future<List<Map<String, dynamic>>> getRequestsByStatus(String status) async {
    final url = Uri.parse('$baseUrl/get_terminal_requests.php?status=$status');
    print("➡️ Fetching terminal requests ($status) from $url");

    final resp = await http.get(
      url,
      headers: const {'Accept': 'application/json'},
    );

    print("⬅️ Response ${resp.statusCode}: ${resp.body}");

    if (resp.statusCode != 200) {
      throw Exception('Server error: ${resp.statusCode}');
    }

    final data = jsonDecode(utf8.decode(resp.bodyBytes));

    if (data['success'] == true && data['data'] is List) {
      return List<Map<String, dynamic>>.from(data['data']);
    } else {
      throw Exception(data['message'] ?? 'No terminal requests found');
    }
  }

  /// Approve or reject a terminal request
  ///
  /// [id] - The terminal request ID
  /// [isAccepted] - true to accept, false to reject
  /// [reason] - Optional reason for rejection (required if isAccepted == false)
  /// [rejectedBy] - Optional username or admin name who rejected
  Future<void> handleRequest(
      int id,
      bool isAccepted, {
        String? reason,
        String? rejectedBy,
      }) async {
    final url = Uri.parse('$baseUrl/handle_terminal_requests.php');
    print("➡️ Sending handleRequest($id, $isAccepted) to $url");

    final body = {
      'id': id,
      'isAccepted': isAccepted,
    };

    if (!isAccepted) {
      if (reason != null && reason.isNotEmpty) body['reason'] = reason;
      if (rejectedBy != null && rejectedBy.isNotEmpty) body['rejectedBy'] = rejectedBy;
    }

    final resp = await http.post(
      url,
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(body),
    );

    print("⬅️ Response ${resp.statusCode}: ${resp.body}");

    if (resp.statusCode != 200) {
      throw Exception('Server error: ${resp.statusCode}');
    }

    final data = jsonDecode(utf8.decode(resp.bodyBytes));
    if (data['success'] != true) {
      throw Exception(data['message'] ?? 'Failed to update request');
    }

    print("✅ Request handled successfully: $data");
  }
}
