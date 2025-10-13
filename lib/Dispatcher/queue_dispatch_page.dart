import 'package:flutter/material.dart';
import 'package:vango2/service/queue_dispatch_service.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class QueueDispatchPage extends StatefulWidget {
  final int dispatcherId;
  final int terminalId;

  const QueueDispatchPage({
    super.key,
    required this.dispatcherId,
    required this.terminalId,
  });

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
  Future<List<String>>? _vansFuture;
  late Future<List<String>> _cooperativesFuture;
  late Future<List<String>> _destinationsFuture;

  @override
  void initState() {
    super.initState();
    // drivers by terminalId
    _driversFuture = QueueDispatchService.fetchDrivers(widget.terminalId);
    // cooperatives & destinations by dispatcher, fallback to terminal
    _cooperativesFuture = QueueDispatchService.fetchCooperatives(
      dispatcherId: widget.dispatcherId,
      terminalId: widget.terminalId,
    );
    _destinationsFuture = QueueDispatchService.fetchDestinations(
      dispatcherId: widget.dispatcherId,
      terminalId: widget.terminalId,
    );
  }

  Future<void> _queueDispatch() async {
    if (!_formKey.currentState!.validate()) return;

    final response = await QueueDispatchService.queueDispatch(
      dispatcherId: widget.dispatcherId,
      terminalId: widget.terminalId,
      driverName: _selectedDriver!,
      vanPlate: _selectedVan!,
      cooperativeName: _selectedCooperative ?? "",
      destination: _selectedDestination!,
    );

    final success = response['success'] == true;
    final message = response['message'] ?? 'Unknown error';

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: success ? Colors.green : Colors.redAccent,
    ));
    if (success) Navigator.pop(context, true);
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
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: LinearProgressIndicator(color: colorBlue),
          );
        }
        if (snapshot.hasError) {
          return Text('Error loading $label', style: const TextStyle(color: Colors.red));
        }
        final items = snapshot.data ?? const <String>[];
        if (items.isEmpty) {
          return Text('No $label available', style: const TextStyle(color: Colors.grey));
        }

        // Auto-select the only option (quality of life)
        if (value == null && items.length == 1) {
          // ignore: invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member
          WidgetsBinding.instance.scheduleFrameCallback((_) {
            if (!mounted) return;
            onChanged(items.first);
          });
        }

        return DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            labelText: label,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
          items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
          onChanged: onChanged,
          validator: (val) => val == null ? validatorMessage : null,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Queue Dispatch"), backgroundColor: colorBlue),
      backgroundColor: colorLightBlue,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                const Text("Van Queue Form",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: colorBlue)),
                const SizedBox(height: 20),

                _buildDropdown(
                  label: "Driver",
                  future: _driversFuture,
                  value: _selectedDriver,
                  onChanged: (val) {
                    setState(() {
                      _selectedDriver = val;
                      _selectedVan = null;
                      _vansFuture = val != null
                          ? QueueDispatchService.fetchVansByDriver(val)
                          : null;
                    });
                  },
                  validatorMessage: "Please select a driver",
                ),
                const SizedBox(height: 16),

                if (_selectedDriver != null && _vansFuture != null)
                  _buildDropdown(
                    label: "Van",
                    future: _vansFuture!,
                    value: _selectedVan,
                    onChanged: (val) => setState(() => _selectedVan = val),
                    validatorMessage: "Please select a van",
                  )
                else
                  const Text("Select a driver to see available vans.", style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 16),

                _buildDropdown(
                  label: "Cooperative",
                  future: _cooperativesFuture,
                  value: _selectedCooperative,
                  onChanged: (val) => setState(() => _selectedCooperative = val),
                  validatorMessage: "Please select a cooperative",
                ),
                const SizedBox(height: 16),

                _buildDropdown(
                  label: "Destination",
                  future: _destinationsFuture,
                  value: _selectedDestination,
                  onChanged: (val) => setState(() => _selectedDestination = val),
                  validatorMessage: "Please select a destination",
                ),
                const SizedBox(height: 24),

                ElevatedButton(
                  onPressed: _queueDispatch,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorBlue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                  ),
                  child: const Text("Queue Dispatch", style: TextStyle(color: Colors.white, fontSize: 16)),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    side: const BorderSide(color: colorBlue),
                  ),
                  child: const Text("Cancel", style: TextStyle(color: colorBlue)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
