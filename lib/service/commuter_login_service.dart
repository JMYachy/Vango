import 'dart:convert';
import 'package:http/http.dart' as http;

class CommuterLoginService {
  // Replace this with your actual local or remote server endpoint
  static const String _url = 'http://vangoph.com/api/commuter_login.php';

  // Attempt to log in and return commuterId if successful
  static Future<int?> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse(_url),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return int.tryParse(data['commuterId'].toString());
        }
      } else if (response.statusCode == 401) {
        // Unauthorized: Invalid credentials
        return null;
      } else {
        // Handle other error responses
        print("Server error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("Error during login: $e");
      return null;
    }
  }
}
