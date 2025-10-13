import 'package:flutter/material.dart';
import 'package:vango2/service/dispatch_service.dart'; // ✅ Correct import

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
  List<Map<String, dynamic>> _records = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    try {
      final data = await DispatchService.getDispatchRecords(widget.terminalId);
      setState(() {
        _records = data;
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              children: [
                Text(
                  'Dispatch Records\n${widget.terminalName}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 26,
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
                        BoxShadow(color: Colors.black12, blurRadius: 8),
                      ],
                    ),
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator(color: colorBlue))
                        : _error != null
                        ? Center(
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    )
                        : _records.isEmpty
                        ? const Center(
                      child: Text(
                        'No dispatch records found.',
                        style: TextStyle(color: colorBlue),
                      ),
                    )
                        : ListView.separated(
                      itemCount: _records.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (_, i) {
                        final r = _records[i];
                        return ListTile(
                          leading: const Icon(Icons.local_shipping,
                              color: colorBlue),
                          title: Text(
                            'Ticket: ${r['ticketNum'] ?? 'N/A'}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text('Driver: ${r['driverName'] ?? ''}'),
                              Text('Van: ${r['plateNum'] ?? ''}'),
                              Text('Cooperative: ${r['cooperativeName'] ?? ''}'),
                              Text('Date: ${r['date'] ?? ''}'),
                              Text('Male: ${r['maleQuantity'] ?? ''}'),
                              Text('Female: ${r['femaleQuantity'] ?? ''}'),
                              Text('Status: ${r['status'] ?? ''}'),
                            ],
                          ),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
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
