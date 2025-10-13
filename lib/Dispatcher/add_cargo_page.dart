import 'package:flutter/material.dart';
import 'package:vango2/service/add_cargo_service.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class AddCargoPage extends StatefulWidget {
  final int terminalId;

  const AddCargoPage({super.key, required this.terminalId});

  @override
  State<AddCargoPage> createState() => _AddCargoPageState();
}

class _AddCargoPageState extends State<AddCargoPage> {
  final _cargoNameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _senderController = TextEditingController();
  final _receiverController = TextEditingController();

  int? _selectedDispatchId;
  String? _selectedDriverName;
  String? _selectedPlateNumber;

  late Future<List<Map<String, dynamic>>> _dispatchFuture;

  @override
  void initState() {
    super.initState();
    _dispatchFuture = AddCargoService.fetchWaitingDispatches(widget.terminalId);
  }

  Future<void> _addCargo() async {
    if (_cargoNameController.text.isEmpty ||
        _quantityController.text.isEmpty ||
        _senderController.text.isEmpty ||
        _receiverController.text.isEmpty ||
        _selectedDispatchId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields and select a dispatch.')),
      );
      return;
    }

    final response = await AddCargoService.addCargo(
      item: _cargoNameController.text,
      quantity: int.parse(_quantityController.text),
      sender: _senderController.text,
      receiver: _receiverController.text,
      terminalId: widget.terminalId,
      dispatchId: _selectedDispatchId!,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response['message'] ?? 'Request completed.')),
    );

    if (response['success'] == true) {
      Navigator.pop(context, true);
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
                const Text(
                  'Add Cargo',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 28,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: FutureBuilder<List<Map<String, dynamic>>>(
                      future: _dispatchFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        final dispatches = snapshot.data ?? [];

                        if (dispatches.isEmpty) {
                          return const Center(
                            child: Text(
                              "No available dispatches found.",
                              style: TextStyle(color: colorBlue),
                            ),
                          );
                        }

                        return ListView(
                          children: [
                            DropdownButtonFormField<int>(
                              decoration: const InputDecoration(labelText: 'Select Dispatch'),
                              items: dispatches.map((dispatch) {
                                return DropdownMenuItem<int>(
                                  value: dispatch['dispatchId'],
                                  child: Text(
                                    'Driver: ${dispatch['driverName']} - Van: ${dispatch['vanPlateNumber']}',
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedDispatchId = value;
                                  final selected = dispatches.firstWhere(
                                        (d) => d['dispatchId'] == value,
                                  );
                                  _selectedDriverName = selected['driverName'];
                                  _selectedPlateNumber = selected['vanPlateNumber'];
                                });
                              },
                            ),
                            const SizedBox(height: 12),
                            Text('Driver: ${_selectedDriverName ?? 'Not selected'}'),
                            Text('Van: ${_selectedPlateNumber ?? 'Not selected'}'),
                            const Divider(),
                            TextField(
                              controller: _cargoNameController,
                              decoration: const InputDecoration(labelText: 'Cargo Name'),
                            ),
                            TextField(
                              controller: _quantityController,
                              decoration: const InputDecoration(labelText: 'Quantity'),
                              keyboardType: TextInputType.number,
                            ),
                            TextField(
                              controller: _senderController,
                              decoration: const InputDecoration(labelText: 'Sender'),
                            ),
                            TextField(
                              controller: _receiverController,
                              decoration: const InputDecoration(labelText: 'Receiver'),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: _addCargo,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colorBlue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text('Add Cargo'),
                            ),
                          ],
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
