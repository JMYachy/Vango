import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class RegisterTerminalService {
  // Add :8080 if Apache runs on 8080
  static const String apiUrl = "http://vangoph.com/api/register_terminal.php";

  static Future<Map<String, dynamic>> registerTerminal({
    required String terminalName,
    required String address,
    required File businessPermitImage,
    required String username,
    required String password,
    required String firstname,
    required String middlename,
    required String lastname,
    required String gender,
  }) async {
    try {
      final request = http.MultipartRequest("POST", Uri.parse(apiUrl));

      request.fields['terminal_name'] = terminalName;
      request.fields['address'] = address;
      request.fields['username'] = username;
      request.fields['password'] = password;
      request.fields['firstname'] = firstname;
      request.fields['middlename'] = middlename;
      request.fields['lastname'] = lastname;
      request.fields['gender'] = gender;

      request.files.add(await http.MultipartFile.fromPath(
        'business_permit',
        businessPermitImage.path,
      ));

      request.headers['Accept'] = 'application/json';

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode != 200) {
        return {"status": "error", "message": "Server error: ${response.statusCode}"};
      }

      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) {
          return {
            "status": decoded['status'] ?? "error",
            "message": decoded['message'] ?? "Something went wrong",
          };
        } else {
          return {"status": "error", "message": "Unexpected response structure"};
        }
      } on FormatException {
        final preview = response.body.length > 200
            ? response.body.substring(0, 200)
            : response.body;
        return {"status": "error", "message": "Non-JSON response from server: $preview"};
      }
    } catch (e) {
      return {"status": "error", "message": "Error: $e"};
    }
  }
}
