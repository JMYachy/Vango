import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class RegisterDriverVanService {
  static const String _url = "https://vangoph.com/api/register_driver_van.php";

  static Future<bool> registerDriverVan({
    required Map<String, String> fields,
    required Map<String, File> files,
  }) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse(_url));

      // Text fields
      fields.forEach((key, value) {
        request.fields[key] = value;
      });

      // File uploads
      for (var entry in files.entries) {
        if (await entry.value.exists()) {
          request.files.add(await http.MultipartFile.fromPath(
            entry.key,
            entry.value.path,
          ));
        }
      }

      var response = await request.send();
      final respStr = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = jsonDecode(respStr);
        return data['success'] == true;
      } else {
        print("Server error: ${response.statusCode}, $respStr");
        return false;
      }
    } catch (e) {
      print("Error in registerDriverVan: $e");
      return false;
    }
  }
}
