import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vango2/service/manage_dispatch_service.dart'
    show ManageDispatchService;
import 'add_cargo_page.dart';
import 'queue_dispatch_page.dart';
import 'dispatch_van_page.dart';

// Colors
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ManageDispatchPage extends StatefulWidget {
  final String terminalName;
  final int terminalId;
  final int dispatcherId; // ✅ added to fix missing argument

  const ManageDispatchPage({
    super.key,
    required this.terminalName,
    required this.terminalId,
    required this.dispatcherId, // ✅ required now
  });

  @override
  State<ManageDispatchPage> createState() => _ManageDispatchPageState();
}

class _ManageDispatchPageState extends State<ManageDispatchPage> {
  String _filter = 'dispatch'; // 'dispatch' | 'cargo'
  late Future<List<Map<String, dynamic>>> _futureData;
  final String today = DateFormat('yyyy-MM-dd').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _futureData = _fetchData();
  }

  Future<List<Map<String, dynamic>>> _fetchData() {
    if (_filter == 'cargo') {
      return ManageDispatchService.getCargoByTerminalAndDate(
        widget.terminalId,
        today,
      );
    } else {
      return ManageDispatchService.getDispatchesByTerminalAndDate(
        widget.terminalId,
        today,
      );
    }
  }

  void _reload() {
    setState(() => _futureData = _fetchData());
  }

  void _navigateToDispatchVanPage(BuildContext context, int dispatchId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DispatchVanPage(
          terminalId: widget.terminalId,
          dispatchId: dispatchId,
        ),
      ),
    ).then((_) => _reload());
  }

  // helpers to tolerate both API field names
  String _field(Map<String, dynamic> m, List<String> keys, {String def = ''}) {
    for (final k in keys) {
      final v = m[k];
      if (v != null && v.toString().isNotEmpty) return v.toString();
    }
    return def;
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
            padding:
            const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Text(
                    'Manage Dispatch\n${widget.terminalName}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 26,
                    ),
                  ),
                ),

                // Filter dropdown
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _filter,
                      icon: const Icon(Icons.arrow_drop_down, color: colorBlue),
                      dropdownColor: Colors.white,
                      items: const [
                        DropdownMenuItem(
                          value: 'dispatch',
                          child: Text("Queue Dispatch"),
                        ),
                        DropdownMenuItem(
                          value: 'cargo',
                          child: Text("Add Cargo"),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _filter = val;
                            _futureData = _fetchData();
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // List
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
                    child: FutureBuilder<List<Map<String, dynamic>>>(
                      future: _futureData,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              'Couldn’t load ${_filter == 'cargo' ? 'cargo' : 'dispatch'} for today.\n(${snapshot.error})',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.red),
                            ),
                          );
                        }
                        final data = snapshot.data ?? const [];
                        if (data.isEmpty) {
                          return Center(
                            child: Text(
                              _filter == 'cargo'
                                  ? 'No cargo records for today.'
                                  : 'No dispatch records for today.',
                              style: const TextStyle(color: colorBlue),
                            ),
                          );
                        }

                        return RefreshIndicator(
                          onRefresh: () async => _reload(),
                          child: ListView.separated(
                            itemCount: data.length,
                            separatorBuilder: (context, index) =>
                            const Divider(),
                            itemBuilder: (context, index) {
                              final m = data[index];
                              if (_filter == 'cargo') {
                                final title = _field(m, ['cargoName', 'item'],
                                    def: 'Unnamed');
                                final weight =
                                _field(m, ['weight', 'quantity'], def: 'N/A');
                                final sender =
                                _field(m, ['senderName', 'sender']);
                                final receiver =
                                _field(m, ['receiverName', 'receiver']);
                                final dateStr =
                                _field(m, ['created_at', 'date'], def: today);
                                final status =
                                _field(m, ['status'], def: 'Pending');

                                return ListTile(
                                  title: Text('Cargo: $title',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  subtitle: Text(
                                    'Weight: $weight kg\n'
                                        'Sender: $sender\n'
                                        'Receiver: $receiver\n'
                                        'Date: $dateStr\n'
                                        'Status: $status',
                                  ),
                                  tileColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                );
                              } else {
                                final destination = _field(m, ['destination']);
                                final driver = _field(m, ['driverName']);
                                final van = _field(
                                    m, ['vanPlateNumber', 'plateNum']);
                                final coop =
                                _field(m, ['cooperativeName', 'name']);
                                final dateStr =
                                _field(m, ['date', 'created_at'], def: today);
                                final status = _field(m, ['status'], def: '');

                                return ListTile(
                                  title: Text('Destination: $destination',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text('Driver: $driver'),
                                      Text('Van: $van'),
                                      Text('Cooperative: $coop'),
                                      Text('Date: $dateStr'),
                                      Text('Status: $status'),
                                    ],
                                  ),
                                  tileColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  onTap: () {
                                    final id = m['dispatchId'];
                                    if (id != null) {
                                      _navigateToDispatchVanPage(
                                          context,
                                          int.tryParse(id.toString()) ?? 0);
                                    }
                                  },
                                );
                              }
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Single action button
                Container(
                  padding: const EdgeInsets.all(8),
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
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_filter == 'cargo') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AddCargoPage(
                                  terminalId: widget.terminalId),
                            ),
                          ).then((_) => _reload());
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => QueueDispatchPage(
                                dispatcherId: widget.dispatcherId, // ✅ fixed
                                terminalId: widget.terminalId,
                              ),
                            ),
                          ).then((_) => _reload());
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorBlue,
                        foregroundColor: Colors.white,
                        padding:
                        const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 2,
                      ),
                      child: Text(
                        _filter == 'cargo'
                            ? 'Add Cargo'
                            : 'Queue Dispatch',
                        style: const TextStyle(fontSize: 16),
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
