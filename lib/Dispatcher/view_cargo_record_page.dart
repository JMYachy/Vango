import 'package:flutter/material.dart';
import 'package:vango2/service/cargo_service.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ViewCargoRecordPage extends StatefulWidget {
  final String terminalName;
  final int terminalId;

  const ViewCargoRecordPage({
    super.key,
    required this.terminalName,
    required this.terminalId,
  });

  @override
  State<ViewCargoRecordPage> createState() => _ViewCargoRecordPageState();
}

class _ViewCargoRecordPageState extends State<ViewCargoRecordPage> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = CargoService.getCargoByTerminal(widget.terminalId);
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              children: [
                Text(
                  'Cargo Records\n${widget.terminalName}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 28,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))
                      ],
                    ),
                    child: FutureBuilder<List<Map<String, dynamic>>>(
                      future: _future,
                      builder: (context, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (snap.hasError) {
                          return Center(
                            child: Text("Error: ${snap.error}",
                                style: const TextStyle(color: Colors.red)),
                          );
                        }
                        final data = snap.data ?? [];
                        if (data.isEmpty) {
                          return const Center(
                            child: Text('No cargo records found.',
                                style: TextStyle(color: colorBlue)),
                          );
                        }

                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('Item')),
                              DataColumn(label: Text('Quantity')),
                              DataColumn(label: Text('Date')),
                              DataColumn(label: Text('Sender')),
                              DataColumn(label: Text('Receiver')),
                              DataColumn(label: Text('Terminal')),
                              DataColumn(label: Text('Driver')),
                              DataColumn(label: Text('Plate No.')),
                            ],
                            rows: data.map((r) {
                              return DataRow(cells: [
                                DataCell(Text((r['item'] ?? r['cargoName'] ?? '').toString())),
                                DataCell(Text((r['quantity'] ?? r['weight'] ?? '').toString())),
                                DataCell(Text((r['date'] ?? r['created_at'] ?? '').toString())),
                                DataCell(Text((r['sender'] ?? r['senderName'] ?? '').toString())),
                                DataCell(Text((r['receiver'] ?? r['receiverName'] ?? '').toString())),
                                DataCell(Text((r['terminalName'] ?? '').toString())),
                                DataCell(Text((r['driverFullName'] ?? 'N/A').toString())),
                                DataCell(Text((r['plateNum'] ?? 'N/A').toString())),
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
