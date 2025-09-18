import 'package:flutter/material.dart';
import 'view_schedule_page.dart';
import 'view_cargo_page.dart';
import 'view_trip_records_page.dart';
import 'rental_request_page.dart';

// Color palette (reuse from main_dashboard.dart)
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class DriverDashboard extends StatelessWidget {
  final String driverFullName;
  final String terminalName;

  const DriverDashboard({
    super.key,
    required this.driverFullName,
    required this.terminalName,
  });

  @override
  Widget build(BuildContext context) {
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
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'Driver Dashboard\n$driverFullName',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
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
                        _buildMenuButton(
                          context,
                          'View Schedule',
                          Icons.schedule,
                          ViewSchedulePage(terminalName: terminalName),
                        ),
                        _buildMenuButton(
                          context,
                          'View Cargo',
                          Icons.local_shipping,
                          ViewCargoPage(driverFullName: driverFullName),
                        ),
                        _buildMenuButton(
                          context,
                          'View Trip Records',
                          Icons.assignment,
                          ViewTripRecordsPage(driverFullName: driverFullName),
                        ),
                        _buildMenuButton(
                          context,
                          'Rental Request',
                          Icons.request_page,
                          const RentalRequestPage(),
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
        backgroundColor: colorBlue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: 2,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}