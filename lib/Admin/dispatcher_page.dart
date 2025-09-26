import 'package:flutter/material.dart';
import 'package:vango2/service/dispatcher_service.dart' show DispatcherService;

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
  List<Map<String, dynamic>> _terminals = [];
  bool _isLoading = true;
  String? _error;
  int? _selectedTerminalId;

  @override
  void initState() {
    super.initState();
    _loadTerminals();
  }

  Future<void> _loadTerminals() async {
    try {
      final terms = await DispatcherService.getTerminals();
      setState(() {
        _terminals = terms;
      });
      _fetchDispatchers();
    } catch (e) {
      setState(() {
        _error = "Failed to load terminals: $e";
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchDispatchers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final dispatchers = _selectedTerminalId == null
          ? await DispatcherService.getDispatchers()
          : await DispatcherService.getDispatchersByTerminal(_selectedTerminalId!);

      setState(() {
        _dispatchers = dispatchers;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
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
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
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

                // 🔽 Styled dropdown for terminals
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colorBlue, width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: DropdownButton<int>(
                    value: _selectedTerminalId,
                    isExpanded: true,
                    underline: const SizedBox(),
                    icon: const Icon(Icons.arrow_drop_down, color: colorBlue),
                    style: const TextStyle(
                      color: colorBlue,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    hint: const Text(
                      "Select Terminal",
                      style: TextStyle(color: colorBlue, fontWeight: FontWeight.w600),
                    ),
                    items: [
                      const DropdownMenuItem<int>(
                        value: null,
                        child: Text("All Terminals"),
                      ),
                      ..._terminals.map((t) {
                        return DropdownMenuItem<int>(
                          value: int.parse(t['terminalId'].toString()),
                          child: Text(t['terminalName'].toString()),
                        );
                      }).toList(),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedTerminalId = value;
                      });
                      _fetchDispatchers();
                    },
                  ),
                ),

                const SizedBox(height: 16),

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
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _error != null
                        ? Center(
                      child: Text("Error: $_error",
                          style: const TextStyle(color: Colors.red)),
                    )
                        : _dispatchers.isEmpty
                        ? const Center(
                      child: Text(
                        'No dispatchers found.',
                        style: TextStyle(color: colorBlue),
                      ),
                    )
                        : RefreshIndicator(
                      onRefresh: _fetchDispatchers,
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: _dispatchers.length,
                        separatorBuilder: (context, index) =>
                        const Divider(),
                        itemBuilder: (context, index) {
                          final d = _dispatchers[index];
                          return ListTile(
                            leading: const Icon(Icons.person,
                                color: colorBlue),
                            title: Text(
                              '${d['firstname']} ${d['lastname']}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              'Username: ${d['username']}\n'
                                  'Terminal: ${d['terminal'] ?? 'N/A'}\n'
                                  'Status: ${d['status']}',
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(8),
                            ),
                            tileColor: Colors.white,
                          );
                        },
                      ),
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
