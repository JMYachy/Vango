import 'package:flutter/material.dart';
import 'package:vango2/service/cargo_record_service.dart' show CargoRecordService;


// Color palette (reuse from main_dashboard.dart)
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ViewCargoRecordPage extends StatelessWidget {
  final String terminalName;
  final int terminalId;

  const ViewCargoRecordPage({super.key, required this.terminalName, required this.terminalId});

  Future<List<Map<String, dynamic>>> _fetchCargoRecords() async {
    final result = await CargoRecordService.getCargoRecords(terminalId);

    if (result["success"] == true && result["cargoRecords"] != null) {
      return List<Map<String, dynamic>>.from(result["cargoRecords"]);
    } else {
      return [];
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
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'Cargo Records\n$terminalName',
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
                      future: _fetchCargoRecords(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                          return const Center(child: Text('No cargo records found.', style: TextStyle(color: colorBlue)));
                        }

                        final cargoRecords = snapshot.data!;

                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('Item')),
                              DataColumn(label: Text('Quantity')),
                              DataColumn(label: Text('Date')),
                              DataColumn(label: Text('Sender')),
                              DataColumn(label: Text('Receiver')),
                              DataColumn(label: Text('Terminal Name')),
                              DataColumn(label: Text('Driver Name')),
                              DataColumn(label: Text('Plate Number')),
                            ],
                            rows: cargoRecords.map((record) {
                              return DataRow(cells: [
                                DataCell(Text(record['item'].toString())),
                                DataCell(Text(record['quantity'].toString())),
                                DataCell(Text(record['date'].toString())),
                                DataCell(Text(record['sender'].toString())),
                                DataCell(Text(record['receiver'].toString())),
                                DataCell(Text(record['terminalName'].toString())),
                                DataCell(Text(record['driverFullName']?.toString() ?? 'N/A')),
                                DataCell(Text(record['plateNum']?.toString() ?? 'N/A')),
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