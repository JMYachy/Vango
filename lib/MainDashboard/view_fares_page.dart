import 'package:flutter/material.dart';
import '../service/view_fares_service.dart' show ViewFaresService;

// Color palette
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ViewFaresPage extends StatefulWidget {
  const ViewFaresPage({super.key});

  @override
  State<ViewFaresPage> createState() => _ViewFaresPageState();
}

class _ViewFaresPageState extends State<ViewFaresPage> {
  List<Map<String, dynamic>> _fareData = [];
  List<Map<String, dynamic>> _terminals = [];
  List<String> _destinations = [];
  int? _selectedTerminalId;
  String? _selectedDestination;

  @override
  void initState() {
    super.initState();
    _fetchTerminals();
  }

  Future<void> _fetchTerminals() async {
    final terminals = await ViewFaresService.getTerminals();
    setState(() {
      _terminals = terminals;
      if (_terminals.isNotEmpty) {
        _selectedTerminalId = _terminals.first['terminalId'];
        _fetchDestinations();
      }
    });
  }

  Future<void> _fetchDestinations() async {
    if (_selectedTerminalId == null) return;
    final destinations =
    await ViewFaresService.getDestinations(_selectedTerminalId!);
    setState(() {
      _destinations = destinations;
      _selectedDestination =
      _destinations.isNotEmpty ? _destinations.first : null;
      _fetchFareData();
    });
  }

  Future<void> _fetchFareData() async {
    if (_selectedTerminalId == null) return;
    final fares = await ViewFaresService.getFares(
        _selectedTerminalId!, _selectedDestination);
    setState(() {
      _fareData = fares;
    });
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
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 24.0, bottom: 8.0),
                child: Text(
                  'View Fares',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 26,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: DropdownButtonFormField<int>(
                  value: _selectedTerminalId,
                  items: _terminals
                      .map((terminal) => DropdownMenuItem<int>(
                    value: terminal['terminalId'] as int,
                    child: Text(terminal['terminalName']),
                  ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedTerminalId = value;
                    });
                    _fetchDestinations();
                  },
                  decoration: const InputDecoration(
                    labelStyle: TextStyle(
                      fontSize: 20,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    filled: true,
                    fillColor: Colors.white70,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: DropdownButtonFormField<String>(
                  value: _selectedDestination,
                  items: _destinations
                      .map((destination) => DropdownMenuItem<String>(
                    value: destination,
                    child: Text(destination),
                  ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedDestination = value;
                    });
                    _fetchFareData();
                  },
                  decoration: const InputDecoration(
                    labelStyle: TextStyle(
                      fontSize: 20,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    filled: true,
                    fillColor: Colors.white70,
                  ),
                ),
              ),
              Expanded(
                child: _fareData.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                  itemCount: _fareData.length,
                  itemBuilder: (context, index) {
                    final data = _fareData[index];
                    return Card(
                      margin: const EdgeInsets.all(8.0),
                      child: ListTile(
                        title: Text('Destination: ${data['destination']}'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Category: ${data['category']}'),
                            Text('Fare: ${data['fare']}'),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}