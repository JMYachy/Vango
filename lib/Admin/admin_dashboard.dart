import 'package:flutter/material.dart';
import 'package:vango2/MainDashboard/view_fares_page.dart';
import '../login_screen.dart';
import 'owner_accounts_page.dart';
import 'manager_accounts_page.dart'; // <-- Import ManagerAccountsPage
import 'terminal_page.dart';
import 'dispatcher_page.dart';
import 'driver_page.dart';
import 'cooperative_page.dart';
import 'van_page.dart';
import 'commuter_page.dart';
import 'report_page.dart';
import 'terminal_request_page.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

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
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Admin Dashboard',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 28,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout, color: Colors.white),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const LoginScreen()),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      _buildMenuButton(context, 'Terminal Owners', Icons.person, () => const OwnerAccountsPage()),
                      _buildMenuButton(context, 'Managers', Icons.manage_accounts, () => const ManagerAccountsPage()), // <-- Added Managers button
                      _buildMenuButton(context, 'Terminals', Icons.location_city, () => const TerminalPage()),
                      _buildMenuButton(context, 'Dispatchers', Icons.group, () => const DispatcherPage()),
                      _buildMenuButton(context, 'Drivers', Icons.directions_car, () => const DriverPage()),
                      _buildMenuButton(context, 'Vans', Icons.directions_bus, () => const VanPage()),
                      _buildMenuButton(context, 'Fares', Icons.attach_money, () => const ViewFaresPage()),
                      _buildMenuButton(context, 'Reports', Icons.bar_chart, () => const ReportPage()),
                      _buildMenuButton(context, 'Cooperatives', Icons.groups, () => const CooperativePage()),
                      _buildMenuButton(context, 'Commuters', Icons.people, () => const CommuterPage()),
                      _buildMenuButton(context, 'Terminal Requests', Icons.pending, () => const TerminalRequestsPage()),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context, String title, IconData icon, Widget Function() pageBuilder) {
    return ElevatedButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => pageBuilder()),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white.withOpacity(0.95),
        foregroundColor: colorBlue,
        padding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 4,
        shadowColor: Colors.black26,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: colorBlue),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: colorBlue,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}