import 'package:flutter/material.dart';
import 'package:vango2/service/terminal_schedule_service.dart'
    show TerminalScheduleService;

// Color palette
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ViewTerminalSchedulePage extends StatefulWidget {
  const ViewTerminalSchedulePage({super.key});

  @override
  State<ViewTerminalSchedulePage> createState() =>
      _ViewTerminalSchedulePageState();
}

class _ViewTerminalSchedulePageState extends State<ViewTerminalSchedulePage> {
  List<Map<String, dynamic>> _scheduleData = [];
  List<Map<String, dynamic>> _terminals = [];
  String? _selectedTerminal;

  @override
  void initState() {
    super.initState();
    _fetchTerminals();
  }

  Future<void> _fetchTerminals() async {
    try {
      final terminals = await TerminalScheduleService.getActiveTerminals();
      setState(() {
        _terminals = terminals;
        if (_terminals.isNotEmpty) {
          _selectedTerminal = _terminals.first['terminalName'];
          _fetchScheduleData();
        }
      });
    } catch (e) {
      print("Error fetching terminals: $e");
    }
  }

  Future<void> _fetchScheduleData() async {
    if (_selectedTerminal == null) return;
    try {
      final schedule =
      await TerminalScheduleService.getTerminalSchedule(_selectedTerminal!);
      setState(() {
        _scheduleData = schedule;
      });
    } catch (e) {
      print("Error fetching schedule: $e");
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
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 24.0, bottom: 8.0),
                child: Text(
                  'Terminal Schedule',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 26,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: DropdownButtonFormField<String>(
                  value: _selectedTerminal,
                  items: _terminals
                      .map(
                        (terminal) => DropdownMenuItem<String>(
                      value: terminal['terminalName'],
                      child: Text(terminal['terminalName']),
                    ),
                  )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedTerminal = value;
                    });
                    _fetchScheduleData();
                  },
                  decoration: InputDecoration(
                    labelStyle: const TextStyle(
                      fontSize: 20,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.black),
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.8),
                  ),
                ),
              ),
              Expanded(
                child: _scheduleData.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                  itemCount: _scheduleData.length,
                  itemBuilder: (context, index) {
                    final data = _scheduleData[index];
                    return Card(
                      margin: const EdgeInsets.all(8.0),
                      child: ListTile(
                        title: Text('Terminal: ${data['terminalName']}'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Driver: ${data['driverName']}'),
                            Text('Van Plate: ${data['plateNum']}'),
                            Text(
                                'Cooperative: ${data['cooperativeName']}'),
                            Text('Date: ${data['date']}'),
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
