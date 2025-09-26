import 'package:flutter/material.dart';
import 'package:vango2/service/auth_login_service.dart';

import 'Admin/admin_dashboard.dart';
import 'Owner/owner_dashboard.dart';
import 'Dispatcher/dispatcher_dashboard.dart';
import 'Driver/driver_dashboard.dart';
import 'Commuter/commuter_dashboard.dart';
import 'Manager/manager_dashboard.dart'; // ✅ Add manager dashboard import
import 'register_commuter_page.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Future<void> _login() async {
    final result = await AuthLoginService.login(
      usernameController.text.trim(),
      passwordController.text,
    );

    print("🔎 Login result: $result"); // Debug

    if (result['status'] == 'success') {
      final role = (result['role'] ?? '').toString();

      // Clear fields
      usernameController.clear();
      passwordController.clear();

      if (role == 'Admin') {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminDashboard()));
      } else if (role == 'Owner') {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => OwnerDashboard(
            terminalId: int.tryParse(result['terminalId']?.toString() ?? '0') ?? 0,
            terminalName: result['terminalName']?.toString() ?? 'Unknown Terminal',
            managerUsername: result['username'] ?? '',
          ),
        ));
      } else if (role == 'Manager') {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => ManagerDashboard(
            terminalId: int.tryParse(result['terminalId']?.toString() ?? '0') ?? 0,
            terminalName: result['terminalName']?.toString() ?? 'Unknown Terminal',
            managerUsername: result['username'] ?? '',
          ),
        ));
      } else if (role == 'Dispatcher') {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => DispatcherDashboard(username: result['username'] ?? ''),
        ));
      } else if (role == 'Driver') {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => DriverDashboard(
            terminalName: result['terminalName']?.toString() ?? 'Unknown Terminal',
            driverFullName: '${result['firstname'] ?? ''} ${result['lastname'] ?? ''}',
          ),
        ));
      } else if (role == 'Commuter') {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => CommuterDashboard(commuterId: result['id'] ?? 0),
        ));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unknown role')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Login failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            colors: [colorEmerald, colorBlue, colorLightBlue],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/images/VanGo.png', height: 300),
                  const SizedBox(height: 16),
                  TextField(
                    controller: usernameController,
                    decoration: InputDecoration(
                      labelText: 'Username',
                      border: OutlineInputBorder(
                        borderSide: const BorderSide(color: colorBlue),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(
                        borderSide: const BorderSide(color: colorBlue),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorBlue,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(fontSize: 18),
                      ),
                      child: const Text('Login', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const RegisterCommuterPage()));
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: colorBlue),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(fontSize: 18, color: colorBlue),
                      ),
                      child: const Text('Sign Up', style: TextStyle(color: colorBlue)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
