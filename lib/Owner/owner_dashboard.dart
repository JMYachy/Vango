import 'package:flutter/material.dart';
import '../login_screen.dart';
import '../data_screen.dart';
import 'driver_accounts_page.dart';
import 'dispatcher_management_page.dart';
import 'van_management_page.dart';
import 'cargo_records_page.dart';
import 'dispatch_records_page.dart';
import 'cooperative_management_page.dart';
import 'membership_requests_page.dart';
import 'manage_fare_page.dart';
import 'manager_management_page.dart'; // <-- Import this

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class OwnerDashboard extends StatelessWidget {
  final int terminalId;
  final String terminalName;
  final String managerUsername;

  const OwnerDashboard({
    super.key,
    required this.terminalId,
    required this.terminalName,
    required this.managerUsername,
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
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Owner Dashboard',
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
                const SizedBox(height: 16),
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
                        _buildMenuButton(context, 'Drivers', Icons.person, 'drivers'),
                        _buildMenuButton(context, 'Dispatchers', Icons.group, 'dispatchers'),
                        _buildMenuButton(context, 'Vans', Icons.directions_bus, 'vans'),
                        _buildMenuButton(context, 'Cargo Records', Icons.local_shipping, 'cargo'),
                        _buildMenuButton(context, 'Dispatch Records', Icons.assignment, 'dispatch_records'),
                        _buildMenuButton(context, 'Cooperative', Icons.business, 'cooperative'),
                        _buildMenuButton(context, 'Membership Requests', Icons.pending, 'membership_requests'),
                        _buildMenuButton(context, 'Manage Fare', Icons.monetization_on, 'manage_fare'),
                        _buildMenuButton(context, 'Manage Managers', Icons.manage_accounts, 'manage_managers'), // <-- Updated button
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

  Widget _buildMenuButton(BuildContext context, String title, IconData icon, String route) {
    return ElevatedButton(
      onPressed: () {
        if (route == 'drivers') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DriverAccountsPage(terminalId: terminalId),
            ),
          );
        } else if (route == 'dispatchers') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DispatcherManagementPage(
                terminalId: terminalId,
                terminalName: terminalName,
              ),
            ),
          );
        } else if (route == 'vans') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => VanManagementPage(
                terminalId: terminalId,
                terminalName: terminalName,
              ),
            ),
          );
        } else if (route == 'cargo') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CargoRecordsPage(
                terminalId: terminalId,
                terminalName: terminalName,
              ),
            ),
          );
        } else if (route == 'dispatch_records') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DispatchRecordsPage(
                terminalId: terminalId,
                terminalName: terminalName,
              ),
            ),
          );
        } else if (route == 'cooperative') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CooperativeManagementPage(),
            ),
          );
        } else if (route == 'membership_requests') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MembershipRequestsPage(managerUsername: managerUsername),
            ),
          );
        } else if (route == 'manage_fare') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ManageFarePage(
                terminalId: terminalId,
                terminalName: terminalName,
              ),
            ),
          );
        } else if (route == 'manage_managers') { // <-- Updated navigation
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ManagerManagementPage(
                terminalId: terminalId,
                terminalName: terminalName,
              ),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DataScreen(title: title, terminalId: terminalId, route: route),
            ),
          );
        }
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