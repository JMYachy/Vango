import 'dart:convert';
import 'package:http/http.dart' as http;

class CommuterRegistrationService {
  static const String _baseUrl = "https://vangoph.com/api";

  static Future<bool> registerCommuter({
    required String username,
    required String password,
    required String firstname,
    String? middlename,
    required String lastname,
    required String gender,
    String? birthdate,
    String? address,
    String? contactNumber,
    String? email,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$_baseUrl/register_commuter.php"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "username": username,
          "password": password,
          "firstname": firstname,
          "middlename": middlename,
          "lastname": lastname,
          "gender": gender,
          "birthdate": birthdate,
          "address": address,
          "contactNumber": contactNumber,
          "email": email,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data["success"] == true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }
}
