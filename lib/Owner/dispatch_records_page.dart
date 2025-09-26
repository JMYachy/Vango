import 'package:flutter/material.dart';
import 'package:vango2/service/dispatch_service.dart' show DispatchService;


// Color palette (reuse from main_dashboard.dart)
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class DispatchRecordsPage extends StatefulWidget {
  final int terminalId;
  final String terminalName;

  const DispatchRecordsPage({
    super.key,
    required this.terminalId,
    required this.terminalName,
  });

  @override
  State<DispatchRecordsPage> createState() => _DispatchRecordsPageState();
}

class _DispatchRecordsPageState extends State<DispatchRecordsPage> {
  List<Map<String, dynamic>> _dispatchRecords = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchDispatchRecords();
  }

  Future<void> _fetchDispatchRecords() async {
    try {
      final records = await DispatchService.getDispatchRecords(widget.terminalId);
      setState(() {
        _dispatchRecords = records;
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
                    'Dispatch Records\nfor ${widget.terminalName}',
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
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator(color: colorBlue))
                        : _errorMessage != null
                        ? Center(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    )
                        : _dispatchRecords.isEmpty
                        ? const Center(
                      child: Text(
                        'No dispatch records found.',
                        style: TextStyle(color: colorBlue),
                      ),
                    )
                        : ListView.separated(
                      itemCount: _dispatchRecords.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final record = _dispatchRecords[index];
                        return ListTile(
                          leading: const Icon(Icons.local_shipping, color: colorBlue),
                          title: Text(
                            'Ticket Number: ${record['ticketNum']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Terminal: ${widget.terminalName}'),
                              Text('Driver ID: ${record['driverId']}'),
                              Text('Van ID: ${record['vanId']}'),
                              Text('Cooperative ID: ${record['cooperativeId']}'),
                              Text('Date: ${record['date']}'),
                              Text('Arrival: ${record['arrival']}'),
                              Text('Departure: ${record['departure']}'),
                              Text('Male Quantity: ${record['maleQuantity']}'),
                              Text('Female Quantity: ${record['femaleQuantity']}'),
                              Text('Status: ${record['status']}'),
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
