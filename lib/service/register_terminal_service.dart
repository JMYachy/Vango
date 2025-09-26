import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class RegisterTerminalService {
  static const String apiUrl = "https://vangoph.com/api/register_terminal.php";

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
    String? birthdate,
    String? ownerAddress,
    String? contactNumber,
    String? email,
    String? dateOfBusinessPermitRegistration,
  }) async {
    try {
      final request = http.MultipartRequest("POST", Uri.parse(apiUrl));

      request.fields['terminalName'] = terminalName;
      request.fields['address'] = address;
      request.fields['username'] = username;
      request.fields['password'] = password;
      request.fields['firstname'] = firstname;
      request.fields['middlename'] = middlename;
      request.fields['lastname'] = lastname;
      request.fields['gender'] = gender;

      if (birthdate != null) request.fields['birthdate'] = birthdate;
      if (ownerAddress != null) request.fields['ownerAddress'] = ownerAddress;
      if (contactNumber != null) request.fields['contactNumber'] = contactNumber;
      if (email != null) request.fields['email'] = email;
      if (dateOfBusinessPermitRegistration != null) {
        request.fields['dateOfBusinessPermitRegistration'] = dateOfBusinessPermitRegistration;
      }

      request.files.add(
        http.MultipartFile.fromBytes(
          'businessPermit',
          await businessPermitImage.readAsBytes(),
          filename: businessPermitImage.path.split("/").last,
        ),
      );

      request.headers['Accept'] = 'application/json';
      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode != 200) {
        return {"status": "error", "message": "Server error: ${response.statusCode}"};
      }

      return jsonDecode(response.body);
    } catch (e) {
      return {"status": "error", "message": "Error: $e"};
    }
  }
}
