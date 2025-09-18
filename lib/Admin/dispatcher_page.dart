import 'package:flutter/material.dart';
import 'package:vango2/service/dispatcher_service.dart' show DispatcherService;

// Color palette (reuse from main_dashboard.dart)
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class DispatcherPage extends StatefulWidget {
  const DispatcherPage({super.key});

  @override
  State<DispatcherPage> createState() => _DispatcherPageState();
}

class _DispatcherPageState extends State<DispatcherPage> {
  List<Map<String, dynamic>> _dispatchers = [];
  List<String> _terminals = []; // Unique list of terminal names
  String? _selectedTerminal; // Dropdown selection

  @override
  void initState() {
    super.initState();
    _fetchDispatchers();
  }

  Future<void> _fetchDispatchers() async {
    try {
      final dispatchers = await DispatcherService.getDispatchers();
      final terminals = dispatchers
          .map((d) => (d['terminal'] ?? 'N/A').toString())
          .toSet()
          .toList();

      setState(() {
        _dispatchers = dispatchers;
        _terminals = ["All Terminals", ...terminals]; // Add "All" option
      });
    } catch (e) {
      print("Error fetching dispatchers: $e");
    }
  }

  List<Map<String, dynamic>> get _filteredDispatchers {
    if (_selectedTerminal == null ||
        _selectedTerminal == "All Terminals") {
      return _dispatchers;
    }
    return _dispatchers
        .where((d) => (d['terminal'] ?? 'N/A') == _selectedTerminal)
        .toList();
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
            padding:
            const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'Dispatchers',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                ),

                // 🔽 Dropdown filter
                if (_terminals.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: DropdownButtonFormField<String>(
                      value: _selectedTerminal,
                      hint: const Text("Terminal"),
                      items: _terminals
                          .map((t) => DropdownMenuItem(
                        value: t,
                        child: Text(t),
                      ))
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedTerminal = val;
                        });
                      },
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                      ),
                    ),
                  ),

                // 📋 Dispatcher list
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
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
                    child: _dispatchers.isEmpty
                        ? const Center(child: CircularProgressIndicator())
                        : ListView.separated(
                      itemCount: _filteredDispatchers.length,
                      separatorBuilder: (context, index) =>
                      const Divider(),
                      itemBuilder: (context, index) {
                        final dispatcher = _filteredDispatchers[index];
                        return ListTile(
                          leading: const Icon(Icons.person,
                              color: colorBlue),
                          title: Text(
                            '${dispatcher['firstname']} ${dispatcher['lastname']}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Username: ${dispatcher['username']}\n'
                                'Terminal: ${dispatcher['terminal'] ?? 'N/A'}\n'
                                'Status: ${dispatcher['status']}',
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
