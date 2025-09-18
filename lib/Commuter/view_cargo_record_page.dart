import 'package:flutter/material.dart';
import '../service/cargo_service.dart';

// Color palette (reuse from main_dashboard.dart)
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ViewCargoRecordPage extends StatefulWidget {
  const ViewCargoRecordPage({super.key});

  @override
  State<ViewCargoRecordPage> createState() => _ViewCargoRecordPageState();
}

class _ViewCargoRecordPageState extends State<ViewCargoRecordPage> {
  List<Map<String, dynamic>> _cargoRecords = [];
  List<Map<String, dynamic>> _terminals = [];
  int? _selectedTerminalId;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchTerminals();
  }

  Future<void> _fetchTerminals() async {
    try {
      final terminals = await CargoService.getTerminals();
      setState(() {
        _terminals = terminals;
        if (_terminals.isNotEmpty) {
          _selectedTerminalId = int.tryParse(_terminals.first['terminalId'].toString());
          _fetchCargoByTerminal(_selectedTerminalId!);
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchCargoByTerminal(int terminalId) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final cargo = await CargoService.getCargoByTerminal(terminalId);
      setState(() {
        _cargoRecords = cargo;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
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
                    'Cargo Records',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                ),

                // Dropdown for Terminals
                if (_terminals.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: DropdownButtonFormField<int>(
                      value: _selectedTerminalId,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      items: _terminals.map((terminal) {
                        return DropdownMenuItem<int>(
                          value: int.tryParse(terminal['terminalId'].toString()),
                          child: Text(terminal['terminalName']),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedTerminalId = value;
                          });
                          _fetchCargoByTerminal(value);
                        }
                      },
                    ),
                  ),

                // Cargo Records List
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
                        : _errorMessage != null
                        ? Center(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    )
                        : _cargoRecords.isEmpty
                        ? const Center(
                      child: Text(
                        'No cargo records found.',
                        style: TextStyle(color: colorBlue),
                      ),
                    )
                        : ListView.separated(
                      itemCount: _cargoRecords.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final record = _cargoRecords[index];
                        return ListTile(
                          leading: const Icon(Icons.inventory_2, color: colorBlue),
                          title: Text(
                            'Item: ${record['item']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Quantity: ${record['quantity']}'),
                              Text('Date: ${record['date']}'),
                              Text('Sender: ${record['sender']}'),
                              Text('Receiver: ${record['receiver']}'),
                            ],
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
