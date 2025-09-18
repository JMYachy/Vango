import 'package:flutter/material.dart';
import 'package:vango2/service/trip_schedule_service.dart' show TripScheduleService;

// Color palette (reuse from main_dashboard.dart)
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ViewTripSchedulePage extends StatefulWidget {
  const ViewTripSchedulePage({super.key});

  @override
  State<ViewTripSchedulePage> createState() => _ViewTripSchedulePageState();
}

class _ViewTripSchedulePageState extends State<ViewTripSchedulePage> {
  List<Map<String, dynamic>> _tripSchedules = [];

  @override
  void initState() {
    super.initState();
    _fetchTripSchedules();
  }

  Future<void> _fetchTripSchedules() async {
    try {
      final schedules = await TripScheduleService.getTripSchedules();
      setState(() {
        _tripSchedules = schedules;
      });
    } catch (e) {
      setState(() {
        _tripSchedules = [];
      });
      print("Error: $e");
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
                    'Trip Schedules',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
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
                    child: _tripSchedules.isEmpty
                        ? const Center(child: Text('No trip schedules available for today.', style: TextStyle(color: colorBlue)))
                        : ListView.separated(
                      itemCount: _tripSchedules.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final schedule = _tripSchedules[index];
                        return ListTile(
                          leading: const Icon(Icons.directions_bus, color: colorBlue),
                          title: Text(
                            'Destination: ${schedule['destination']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Terminal: ${schedule['terminalName']}'),
                              Text('Driver: ${schedule['driverName']}'),
                              Text('Plate Number: ${schedule['plateNum']}'),
                              Text('Cooperative: ${schedule['cooperative']}'),
                              Text('Date: ${schedule['date']}'),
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