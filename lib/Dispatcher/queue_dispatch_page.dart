import 'package:flutter/material.dart';
import 'package:vango2/service/queue_dispatch_service.dart' show QueueDispatchService;

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class QueueDispatchPage extends StatefulWidget {
  final int terminalId;

  const QueueDispatchPage({super.key, required this.terminalId});

  @override
  State<QueueDispatchPage> createState() => _QueueDispatchPageState();
}

class _QueueDispatchPageState extends State<QueueDispatchPage> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedDriver;
  String? _selectedVan;
  String? _selectedCooperative;
  String? _selectedDestination;

  late Future<List<String>> _driversFuture;
  late Future<List<String>> _vansFuture;
  late Future<List<String>> _cooperativesFuture;
  late Future<List<String>> _destinationsFuture;

  @override
  void initState() {
    super.initState();
    _driversFuture = QueueDispatchService.fetchDrivers(widget.terminalId);
    _vansFuture = QueueDispatchService.fetchVans(widget.terminalId);
    _cooperativesFuture = QueueDispatchService.fetchCooperatives();
    _destinationsFuture = QueueDispatchService.fetchDestinations(widget.terminalId);
  }

  Future<void> _queueDispatch() async {
    if (_formKey.currentState!.validate()) {
      try {
        final response = await QueueDispatchService.queueDispatch(
          terminalId: widget.terminalId,
          driverName: _selectedDriver!,
          vanPlate: _selectedVan!,
          cooperativeName: _selectedCooperative!,
          destination: _selectedDestination!,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? 'Dispatch queued successfully!')),
        );

        if (response['success'] == true) {
          Navigator.pop(context, true);
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error queuing dispatch: $e')),
        );
      }
    }
  }

  Widget _buildDropdown({
    required String label,
    required Future<List<String>> future,
    required String? value,
    required void Function(String?) onChanged,
    required String validatorMessage,
  }) {
    return FutureBuilder<List<String>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Text('No $label available');
        }
        return DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(labelText: label),
          items: snapshot.data!
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
          onChanged: onChanged,
          validator: (val) => val == null ? validatorMessage : null,
        );
      },
    );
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
                    'Queue Dispatch',
                    style: TextStyle(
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
                        BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: ListView(
                        children: [
                          _buildDropdown(
                            label: 'Driver',
                            future: _driversFuture,
                            value: _selectedDriver,
                            onChanged: (val) => setState(() => _selectedDriver = val),
                            validatorMessage: 'Please select a driver',
                          ),
                          const SizedBox(height: 12),
                          _buildDropdown(
                            label: 'Van',
                            future: _vansFuture,
                            value: _selectedVan,
                            onChanged: (val) => setState(() => _selectedVan = val),
                            validatorMessage: 'Please select a van',
                          ),
                          const SizedBox(height: 12),
                          _buildDropdown(
                            label: 'Cooperative',
                            future: _cooperativesFuture,
                            value: _selectedCooperative,
                            onChanged: (val) => setState(() => _selectedCooperative = val),
                            validatorMessage: 'Please select a cooperative',
                          ),
                          const SizedBox(height: 12),
                          _buildDropdown(
                            label: 'Destination',
                            future: _destinationsFuture,
                            value: _selectedDestination,
                            onChanged: (val) => setState(() => _selectedDestination = val),
                            validatorMessage: 'Please select a destination',
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _queueDispatch,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colorBlue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: 2,
                              ),
                              child: const Text(
                                'Queue Dispatch',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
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