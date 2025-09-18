import 'package:flutter/material.dart';
import 'package:vango2/service/trip_records_service.dart';

// Color palette (reuse from main_dashboard.dart)
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ViewTripRecordsPage extends StatefulWidget {
  final String driverFullName;

  const ViewTripRecordsPage({super.key, required this.driverFullName});

  @override
  State<ViewTripRecordsPage> createState() => _ViewTripRecordsPageState();
}

class _ViewTripRecordsPageState extends State<ViewTripRecordsPage> {
  List<Map<String, dynamic>> _tripRecords = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchTripRecords();
  }

  Future<void> _fetchTripRecords() async {
    try {
      final records = await TripRecordsService.getTripRecords(widget.driverFullName);
      setState(() {
        _tripRecords = records;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _tripRecords = [];
        _isLoading = false;
        _errorMessage = e.toString();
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
                    'Trip Records\n${widget.driverFullName}',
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
                        ? const Center(
                      child: CircularProgressIndicator(color: colorBlue),
                    )
                        : _errorMessage != null
                        ? Center(
                      child: Text(
                        'Error: $_errorMessage',
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    )
                        : _tripRecords.isEmpty
                        ? const Center(
                      child: Text(
                        'No trip records found.',
                        style: TextStyle(color: colorBlue),
                      ),
                    )
                        : ListView.separated(
                      itemCount: _tripRecords.length,
                      separatorBuilder: (context, index) =>
                      const Divider(),
                      itemBuilder: (context, index) {
                        final record = _tripRecords[index];
                        return ListTile(
                          title: Text(
                            'Destination: ${record['destination']}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text('Terminal: ${record['terminalName']}'),
                              Text('Driver: ${record['driverName']}'),
                              Text('Plate Number: ${record['plateNum']}'),
                              Text('Cooperative: ${record['cooperativeName']}'),
                              Text('Date: ${record['date']}'),
                              Text('Arrival Time: ${record['arrival']}'),
                              Text('Departure Time: ${record['departure']}'),
                              Text('Male Quantity: ${record['maleQuantity']}'),
                              Text('Female Quantity: ${record['femaleQuantity']}'),
                              Text('Ticket Number: ${record['ticketNum']}'),
                            ],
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
