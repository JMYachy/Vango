import 'package:flutter/material.dart';
import 'package:vango2/Commuter/gcash_payment_page.dart';
import 'view_trip_schedule_page.dart';
import 'view_cargo_record_page.dart';
import 'request_van_rental_page.dart';
import 'package:vango2/register_driver_van_page.dart';
import 'package:vango2/MainDashboard/view_fares_page.dart';

// Color palette (reuse from main_dashboard.dart)
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class CommuterDashboard extends StatelessWidget {
  final int commuterId;
  const CommuterDashboard({super.key, required this.commuterId});

  @override
  Widget build(BuildContext context) {
    const String managerUsername = 'defaultManager'; // Replace with actual logic if needed

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            colors: [
              colorEmerald,
              colorBlue,
              colorLightBlue,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'Commuter Dashboard',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      children: [
                        _buildMenuButton(context, 'View Trip Schedule', Icons.schedule, const ViewTripSchedulePage()),
                        _buildMenuButton(context, 'View Cargo Record', Icons.local_shipping, const ViewCargoRecordPage()),
                        _buildMenuButton(
                          context,
                          'Apply Membership',
                          Icons.card_membership,
                          RegisterDriverAndVanPage(managerUsername: managerUsername),
                        ),
                        _buildMenuButton(
                          context,
                          'Request Van Rental',
                          Icons.directions_bus,
                          RequestVanRentalPage(commuterId: commuterId),
                        ),
                        _buildMenuButton(context, 'View Fares', Icons.attach_money, const ViewFaresPage()),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const GcashPaymentPage()),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                            backgroundColor: colorBlue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.account_balance_wallet, size: 40, color: Colors.white),
                              SizedBox(height: 8),
                              Text(
                                'Gcash Payment',
                                style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context, String title, IconData icon, Widget page) {
    return ElevatedButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => page),
        );
      },
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.all(16),
        backgroundColor: colorBlue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 2,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: Colors.white),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// --- Add this new page below ---
/*class GcashPaymentPage extends StatelessWidget {
  const GcashPaymentPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Replace with your actual Mongopay code logic
    const String mongopayCode = "MONGOPAY-123456";

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gcash Payment'),
        backgroundColor: colorBlue,
      ),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.qr_code, size: 80, color: colorBlue),
              const SizedBox(height: 16),
              const Text(
                'Your Mongopay Code:',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: colorEmerald),
              ),
              const SizedBox(height: 8),
              Text(
                mongopayCode,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: colorBlue),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorEmerald,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 32),
                ),
                child: const Text('Back', style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}*/