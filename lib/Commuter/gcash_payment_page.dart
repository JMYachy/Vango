import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class GcashPaymentPage extends StatefulWidget {
  const GcashPaymentPage({super.key});

  @override
  State<GcashPaymentPage> createState() => _GcashPaymentPageState();
}

class _GcashPaymentPageState extends State<GcashPaymentPage> {
  bool _loading = false;
  String? _message;

  Future<void> _createPayment() async {
    setState(() {
      _loading = true;
      _message = null;
    });

    try {
      // Call backend to create a GCash payment
      final response = await http.post(
        Uri.parse("https://vangoph.com/api/create_gcash_payment.php"),
        body: {"amount": "50000"}, // amount in centavos (₱500 = 50000)
      );

      if (response.statusCode != 200) {
        setState(() => _message = "Server error: ${response.statusCode}");
        return;
      }

      final data = jsonDecode(response.body);

      if (data['success'] == true && data['checkout_url'] != null) {
        final url = Uri.parse(data['checkout_url']);
        if (await canLaunchUrl(url)) {
          await launchUrl(url, mode: LaunchMode.externalApplication);
        } else {
          setState(() => _message = "⚠️ Could not launch GCash page");
        }
      } else {
        setState(() => _message = data['message'] ?? "⚠️ Payment creation failed");
      }
    } catch (e) {
      setState(() => _message = "❌ Error: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GCash Payment'),
        backgroundColor: const Color(0xFF1D84B5),
      ),
      body: Center(
        child: _loading
            ? const CircularProgressIndicator()
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.qr_code, size: 80, color: Color(0xFF1D84B5)),
            const SizedBox(height: 24),
            const Text(
              'Pay with GCash',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _createPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D84B5),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              ),
              child: const Text(
                "Proceed to Payment",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
            if (_message != null) ...[
              const SizedBox(height: 16),
              Text(
                _message!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
