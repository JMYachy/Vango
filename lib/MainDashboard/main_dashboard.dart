import 'package:flutter/material.dart';
import 'package:vango2/Commuter/request_van_rental_page.dart';
import '../service/commuter_login_service.dart';
import 'view_terminal_schedule_page.dart';
import 'view_fares_page.dart';
import 'register_terminal_page.dart';
import '../register_driver_van_page.dart';
import '../login_screen.dart';
import '../DatabaseHelper.dart';

class MainDashboard extends StatelessWidget {
  const MainDashboard({super.key});

  static const Color colorEmerald = Color(0xFF1F7895);
  static const Color colorBlue = Color(0xFF1D84B5);
  static const Color colorLightBlue = Color(0xFFE9F1F7);

  @override
  Widget build(BuildContext context) {
    const String managerUsername = 'defaultManager';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Custom gradient background
          Container(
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
          ),
          // Main content + button
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const SizedBox(height: 22),
                const Text(
                  "Welcome!",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Image.asset(
                  'assets/images/VanGo.png',
                  height: 300,
                ),
                const SizedBox(height: 5),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.1,
                      children: [
                        _buildMenuButton(
                          context,
                          'View Terminal Schedule',
                          Icons.schedule,
                          const ViewTerminalSchedulePage(),
                        ),
                        _buildRequestVanRentalButton(context),
                        _buildMenuButton(
                          context,
                          'View Fares',
                          Icons.attach_money,
                          const ViewFaresPage(),
                        ),
                        _buildMoreButton(context, managerUsername),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: SizedBox(
                    width: 220,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorBlue,
                        foregroundColor: Colors.white,
                        textStyle: const TextStyle(fontSize: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const LoginScreen()),
                        );
                      },
                      child: const Text('Login or Sign Up'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context, String title, IconData icon, Widget? page) {
    return ElevatedButton(
      onPressed: page != null
          ? () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => page),
        );
      }
          : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: MainDashboard.colorBlue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(color: Colors.white),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: Colors.white),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 16, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildRequestVanRentalButton(BuildContext context) {
    return ElevatedButton(
      onPressed: () async {
        final result = await showDialog<Map<String, String>>(
          context: context,
          builder: (context) => _CommuterLoginDialog(),
        );
        if (result != null && result['success'] == 'true' && result['commuterId'] != null) {
          final commuterId = int.parse(result['commuterId']!);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => RequestVanRentalPage(commuterId: commuterId)),
          );
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: MainDashboard.colorBlue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(color: Colors.white),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.directions_car, size: 40, color: Colors.white),
          SizedBox(height: 8),
          Text('Request Van Rental', style: TextStyle(fontSize: 16, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildMoreButton(BuildContext context, String managerUsername) {
    return ElevatedButton(
      onPressed: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: MainDashboard.colorBlue,
          builder: (context) => Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.card_membership, color: Colors.white),
                  label: const Text('Apply Terminal Membership', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MainDashboard.colorBlue,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RegisterDriverAndVanPage(managerUsername: managerUsername),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add_business, color: Colors.white),
                  label: const Text('Register Terminal', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MainDashboard.colorBlue,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RegisterTerminalPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: MainDashboard.colorBlue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(color: Colors.white),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.more_horiz, size: 40, color: Colors.white),
          SizedBox(height: 8),
          Text('More', style: TextStyle(fontSize: 20, color: Colors.white)),
        ],
      ),
    );
  }
}

class _CommuterLoginDialog extends StatefulWidget {
  @override
  State<_CommuterLoginDialog> createState() => _CommuterLoginDialogState();
}

class _CommuterLoginDialogState extends State<_CommuterLoginDialog> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loginFailed = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: MainDashboard.colorBlue,
      title: const Text('Commuter Login', style: TextStyle(color: Colors.white)),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white54),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
              style: const TextStyle(color: Colors.white),
              validator: (value) => value == null || value.isEmpty ? 'Enter username' : null,
            ),
            TextFormField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Password',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white54),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
              style: const TextStyle(color: Colors.white),
              obscureText: true,
              validator: (value) => value == null || value.isEmpty ? 'Enter password' : null,
            ),
            if (_loginFailed)
              const Padding(
                padding: EdgeInsets.only(top: 8.0),
                child: Text('Invalid credentials', style: TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: MainDashboard.colorBlue,
            foregroundColor: Colors.white,
          ),
    onPressed: () async {
    if (_formKey.currentState!.validate()) {
    final commuterId = await CommuterLoginService.login(
    _usernameController.text,
    _passwordController.text,
    );
    if (commuterId != null) {
    Navigator.pop(context, {
    'success': 'true',
    'commuterId': commuterId.toString()
    });
    } else {
    setState(() {
    _loginFailed = true;
    });
    }
    }
    },

    child: const Text('Login'),
        ),
      ],
    );
  }
}