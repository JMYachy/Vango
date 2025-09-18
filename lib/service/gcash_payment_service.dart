import 'dart:convert';
import 'package:http/http.dart' as http;

class GcashPaymentService {
  // ✅ Replace with your deployed PHP endpoint
  static const String _endpoint =
      "https://vangoph.com/api/create_gcash_payment.php";

  /// ✅ Create a GCash payment session
  /// [amount] must be in centavos (₱500 = 50000)
  static Future<Map<String, dynamic>> createPayment(int amount) async {
    try {
      final response = await http.post(
        Uri.parse(_endpoint),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "amount": amount.toString(),
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["success"] == true && data["checkout_url"] != null) {
          return {
            "success": true,
            "checkout_url": data["checkout_url"],
          };
        } else {
          return {
            "success": false,
            "message": data["message"] ?? "Failed to create GCash payment",
          };
        }
      } else {
        return {
          "success": false,
          "message": "HTTP error: ${response.statusCode}",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Connection error: $e",
      };
    }
  }
}
