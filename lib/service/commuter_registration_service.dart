import 'dart:convert';
import 'package:http/http.dart' as http;

class CommuterRegistrationService {
  // Replace with your actual server IP or domain
  static const String _url = 'http://vangoph.com/api/register_commuter.php';
  //static const String _url = 'http://10.0.2.2/api/register_commuter.php';

  /// Registers a commuter by sending data to the PHP API
  /// Returns `true` if successful, otherwise `false`
  static Future<bool> registerCommuter({
    required String username,
    required String password,
    required String firstname,
    String? middlename,
    required String lastname,
    required String gender,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(_url),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'username': username,
          'password': password,
          'firstname': firstname,
          'middlename': middlename,
          'lastname': lastname,
          'gender': gender,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      } else {
        print('Failed with status code: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error during registration: $e');
      return false;
    }
  }
}
