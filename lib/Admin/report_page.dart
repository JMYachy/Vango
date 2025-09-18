import 'package:flutter/material.dart';
import 'package:vango2/service/report_service.dart' show ReportService;

// Color palette (reuse from main_dashboard.dart)
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  Map<String, Map<String, List<Map<String, dynamic>>>> _categorizedData = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final reports = await ReportService.getReports();
      setState(() {
        _categorizedData = reports.map((terminal, dates) {
          return MapEntry(
            terminal,
            (dates as Map).map((date, records) {
              return MapEntry(date, List<Map<String, dynamic>>.from(records));
            }),
          );
        });
        _isLoading = false;
      });
    } catch (e) {
      print("Error loading reports: $e");
      setState(() {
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
                    'Reports',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                ),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _categorizedData.isEmpty
                      ? const Center(child: Text('No reports found.', style: TextStyle(color: colorBlue)))
                      : ListView(
                    children: _categorizedData.entries.map((terminalEntry) {
                      final terminal = terminalEntry.key;
                      final dates = terminalEntry.value;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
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
                        child: ExpansionTile(
                          title: Text(
                            'Terminal: $terminal',
                            style: const TextStyle(
                              color: colorBlue,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          children: dates.entries.map((dateEntry) {
                            final date = dateEntry.key;
                            final records = dateEntry.value;
                            return ExpansionTile(
                              title: Text(
                                'Date: $date',
                                style: const TextStyle(
                                  color: colorEmerald,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              children: records.map((record) {
                                if (record['type'] == 'cargo') {
                                  return ListTile(
                                    leading: const Icon(Icons.local_shipping, color: colorBlue),
                                    title: Text(
                                      'Cargo: ${record['item']}',
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    subtitle: Text(
                                      'Quantity: ${record['quantity']}, Sender: ${record['sender']}, Receiver: ${record['receiver']}, Van: ${record['vanId']}',
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    tileColor: Colors.white,
                                  );
                                } else if (record['type'] == 'dispatch') {
                                  return ListTile(
                                    leading: const Icon(Icons.directions_bus, color: colorBlue),
                                    title: Text(
                                      'Dispatch: ${record['ticketNum']}',
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    subtitle: Text(
                                      'Driver: ${record['driverId']}, Van: ${record['vanId']}, Male: ${record['maleQuantity']}, Female: ${record['femaleQuantity']}, Status: ${record['status']}',
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    tileColor: Colors.white,
                                  );
                                } else if (record['type'] == 'rental') {
                                  return ListTile(
                                    leading: const Icon(Icons.event, color: colorBlue),
                                    title: Text(
                                      'Rental: ${record['customerName']}',
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    subtitle: Text(
                                      'Contact: ${record['customerContact']}, Destination: ${record['destination']}, Status: ${record['status']}',
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    tileColor: Colors.white,
                                  );
                                }
                                return const SizedBox.shrink();
                              }).toList(),
                            );
                          }).toList(),
                        ),
                      );
                    }).toList(),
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