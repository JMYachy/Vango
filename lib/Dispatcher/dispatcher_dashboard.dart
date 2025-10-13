import 'package:flutter/material.dart';
import 'package:vango2/service/dispatcher_terminal_service.dart'
    show DispatcherTerminalService;
import 'manage_dispatch_page.dart';
import 'view_cargo_record_page.dart';
import 'view_dispatch_record_page.dart';

// Color palette (reuse from main_dashboard.dart)
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class DispatcherDashboard extends StatelessWidget {
  final String username;

  const DispatcherDashboard({super.key, required this.username});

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
            padding:
            const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: FutureBuilder<Map<String, dynamic>>(
              future: DispatcherTerminalService.getTerminalDetails(username),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // ✅ Handle missing data safely
                if (!snapshot.hasData ||
                    snapshot.data == null ||
                    snapshot.data!['success'] != true) {
                  return const Center(
                    child: Text(
                      'Error: Terminal details not found.',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                final data = snapshot.data!;
                // your API returns "terminal"
                final terminal = data['terminal'] ?? data;
                // your API might not return "dispatcher"
                final dispatcher = data['dispatcher'];

                // ✅ Safe parsing for both current & future API versions
                final terminalName =
                    terminal['terminalName']?.toString() ?? 'Unknown Terminal';
                final terminalId =
                    int.tryParse(terminal['terminalId'].toString()) ?? 0;
                final dispatcherId = dispatcher != null
                    ? int.tryParse(dispatcher['dispatcherId'].toString()) ?? 0
                    : (data['dispatcherId'] != null
                    ? int.tryParse(data['dispatcherId'].toString()) ?? 0
                    : 0);

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        'Dispatcher Dashboard\n$terminalName',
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
                          boxShadow: const [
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
                              'Manage Dispatch',
                              Icons.manage_accounts,
                                  () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ManageDispatchPage(
                                      terminalName: terminalName,
                                      terminalId: terminalId,
                                      dispatcherId: dispatcherId, // ✅ safe default = 0
                                    ),
                                  ),
                                );
                              },
                            ),
                            _buildMenuButton(
                              context,
                              'View Cargo Record',
                              Icons.inventory,
                                  () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ViewCargoRecordPage(
                                      terminalName: terminalName,
                                      terminalId: terminalId,
                                    ),
                                  ),
                                );
                              },
                            ),
                            _buildMenuButton(
                              context,
                              'View Dispatch Record',
                              Icons.list_alt,
                                  () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ViewDispatchRecordPage(
                                          terminalName: terminalName,
                                          terminalId: terminalId,
                                        ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context, String title, IconData icon,
      VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: colorBlue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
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
