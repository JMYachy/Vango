import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class AuthLoginService {
  /// Base endpoints
  static const String _httpsEndpoint =
      'https://vangoph.com/api/auth_login.php';
  static const String _httpEndpoint =
      'http://vangoph.com/api/auth_login.php';

  /// Login function
  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    try {
      print("➡️ Trying HTTPS first ($_httpsEndpoint) ...");

      return await _sendRequest(_httpsEndpoint, username, password);
    } on SocketException catch (e) {
      print("⚠️ HTTPS failed with SocketException: $e");
      print("➡️ Falling back to HTTP ($_httpEndpoint) ...");

      // Try HTTP as fallback
      return await _sendRequest(_httpEndpoint, username, password);
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Request failed: $e',
      };
    }
  }

  /// Internal helper to send POST request
  static Future<Map<String, dynamic>> _sendRequest(
      String endpoint, String username, String password) async {
    final resp = await http.post(
      Uri.parse(endpoint),
      headers: const {
        'Accept': 'application/json',
      },
      body: {
        'username': username,
        'password': password,
      },
    );

    print("⬅️ Response ${resp.statusCode}: ${resp.body}");

    if (resp.statusCode != 200) {
      return {
        'status': 'error',
        'message': 'HTTP ${resp.statusCode}',
        'body': resp.body,
      };
    }

    try {
      final data = jsonDecode(utf8.decode(resp.bodyBytes));
      if (data is Map<String, dynamic>) {
        if (!data.containsKey('status') && data.containsKey('success')) {
          data['status'] = data['success'] == true ? 'success' : 'error';
        }
        return data;
      }
      return {
        'status': 'error',
        'message': 'Unexpected response format',
        'raw': resp.body,
      };
    } catch (_) {
      return {
        'status': 'error',
        'message': 'Non-JSON response',
        'raw': resp.body,
      };
    }
  }
}
