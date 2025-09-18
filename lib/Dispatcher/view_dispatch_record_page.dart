import 'package:flutter/material.dart';
import 'package:vango2/service/dispatch_record_service.dart' show DispatchRecordService;


// Color palette (reuse from main_dashboard.dart)
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ViewDispatchRecordPage extends StatelessWidget {
  final String terminalName;
  final int terminalId;

  const ViewDispatchRecordPage({
    super.key,
    required this.terminalName,
    required this.terminalId,
  });

  Future<List<Map<String, dynamic>>> _fetchDispatchRecords() async {
    return await DispatchRecordService.getDispatchRecords(terminalId);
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
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'Dispatch Records\n$terminalName',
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
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: FutureBuilder<List<Map<String, dynamic>>>(
                      future: _fetchDispatchRecords(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              'Error: ${snapshot.error}',
                              style: const TextStyle(color: Colors.red),
                            ),
                          );
                        }
                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return const Center(
                            child: Text(
                              'No dispatch records found.',
                              style: TextStyle(color: colorBlue),
                            ),
                          );
                        }

                        final dispatchRecords = snapshot.data!;

                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('Terminal Name')),
                              DataColumn(label: Text('Driver Name')),
                              DataColumn(label: Text('Plate Number')),
                              DataColumn(label: Text('Cooperative Name')),
                              DataColumn(label: Text('Date')),
                              DataColumn(label: Text('Destination')),
                              DataColumn(label: Text('Arrival Time')),
                              DataColumn(label: Text('Departure Time')),
                              DataColumn(label: Text('Male Quantity')),
                              DataColumn(label: Text('Female Quantity')),
                              DataColumn(label: Text('Ticket Number')),
                              DataColumn(label: Text('Status')),
                            ],
                            rows: dispatchRecords.map((record) {
                              return DataRow(cells: [
                                DataCell(Text(record['terminalName'].toString())),
                                DataCell(
                                    Text(record['driverName']?.toString() ?? 'N/A')),
                                DataCell(Text(record['plateNum']?.toString() ?? 'N/A')),
                                DataCell(Text(
                                    record['cooperativeName']?.toString() ?? 'N/A')),
                                DataCell(Text(record['date'].toString())),
                                DataCell(Text(record['destination'].toString())),
                                DataCell(Text(record['arrival']?.toString() ?? 'N/A')),
                                DataCell(Text(record['departure']?.toString() ?? 'N/A')),
                                DataCell(Text(record['maleQuantity'].toString())),
                                DataCell(Text(record['femaleQuantity'].toString())),
                                DataCell(Text(record['ticketNum'].toString())),
                                DataCell(Text(record['status'].toString())),
                              ]);
                            }).toList(),
                          ),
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
