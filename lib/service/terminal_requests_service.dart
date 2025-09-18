import 'dart:convert';
import 'package:http/http.dart' as http;

class TerminalRequestsService {
  final String baseUrl; // Example: http://vangoph.com/api
  TerminalRequestsService({required this.baseUrl});

  /// Fetch all pending terminal requests
  Future<List<Map<String, dynamic>>> getPendingRequests() async {
    final resp = await http.get(
      Uri.parse('$baseUrl/get_terminal_requests.php'),
      headers: const {'Accept': 'application/json'},
    );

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

  /// Approve or reject a request
  Future<void> handleRequest(int id, bool isAccepted) async {
    final resp = await http.post(
      Uri.parse('$baseUrl/handle_terminal_requests.php'),
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'id': id,
        'isAccepted': isAccepted,
      }),
    );

    if (resp.statusCode != 200) {
      throw Exception('Server error: ${resp.statusCode}');
    }

    final data = jsonDecode(utf8.decode(resp.bodyBytes));
    if (data['success'] != true) {
      throw Exception(data['message'] ?? 'Failed to update request');
    }
  }
}
