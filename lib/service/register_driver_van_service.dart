import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class RegisterDriverVanService {
  // API endpoint
  static const String _url = "http://vangoph.com/api/register_driver_van.php";

  /// Registers driver and van info
  ///
  /// [fields] is a map of text fields.
  /// [files] is a map of file keys to `File` objects.
  /// Returns `true` if successful.
  static Future<bool> registerDriverVan({
    required Map<String, String> fields,
    required Map<String, File> files,
  }) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse(_url));

      // Add text fields
      fields.forEach((key, value) {
        request.fields[key] = value;
      });

      // Add file uploads
      for (var entry in files.entries) {
        if (await entry.value.exists()) {
          request.files.add(await http.MultipartFile.fromPath(
            entry.key,
            entry.value.path,
          ));
        }
      }

      var response = await request.send();

      if (response.statusCode == 200) {
        final respStr = await response.stream.bytesToString();
        final data = jsonDecode(respStr);
        return data['success'] == true;
      } else {
        print("Server error: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      print("Error in registerDriverVan: $e");
      return false;
    }
  }
}
