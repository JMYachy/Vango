import 'package:flutter/material.dart';
import 'package:vango2/service/driver_contact_service.dart' show DriverContactService;
import 'package:vango2/chat_page.dart';

// Color palette (reuse from main_dashboard.dart)
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ContactDriverPage extends StatefulWidget {
  const ContactDriverPage({super.key});

  @override
  State<ContactDriverPage> createState() => _ContactDriverPageState();
}

class _ContactDriverPageState extends State<ContactDriverPage> {
  List<Map<String, dynamic>> _drivers = [];

  @override
  void initState() {
    super.initState();
    _fetchDrivers();
  }

  Future<void> _fetchDrivers() async {
    try {
      final drivers = await DriverContactService.fetchDriverContacts();
      setState(() {
        _drivers = drivers;
      });
    } catch (e) {
      print("Error fetching drivers: $e");
    }
  }

  void _startChat(String driverName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatPage(
          recipientName: driverName,
          userType: 'Commuter',
        ),
      ),
    );
  }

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
                const Padding(
                  padding: EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'Contact Driver',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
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
                    child: _drivers.isEmpty
                        ? const Center(child: Text('No drivers found.', style: TextStyle(color: colorBlue)))
                        : ListView.separated(
                      itemCount: _drivers.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final driver = _drivers[index];
                        return ListTile(
                          leading: const Icon(Icons.person, color: colorBlue),
                          title: Text(
                            'Driver: ${driver['driverName']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Plate Number: ${driver['plateNum']}'),
                              Text('Cooperative: ${driver['cooperative']}'),
                              Text('Terminal: ${driver['terminalName']}'),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.chat, color: colorEmerald),
                            onPressed: () => _startChat(driver['driverName']),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          tileColor: Colors.white,
                        );
                      },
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
}