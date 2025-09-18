import 'package:flutter/material.dart';
import 'package:vango2/service/add_cargo_service.dart' show AddCargoService;


// Color palette (reuse from main_dashboard.dart)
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
  final TextEditingController _cargoNameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _senderController = TextEditingController();
  final TextEditingController _receiverController = TextEditingController();

  int? _selectedDispatchId;
  String? _selectedDriverName;
  String? _selectedPlateNumber;

  Future<List<Map<String, dynamic>>> _fetchWaitingDispatches() async {
    // ⚠️ Replace with API later if needed
    // Currently still fetching from local SQLite for available dispatches
    // If you already have a get_waiting_dispatches.php, hook it here.
    return [
      {"dispatchId": 1, "driverName": "Juan Dela Cruz", "vanPlateNumber": "ABC-123"},
      {"dispatchId": 2, "driverName": "Pedro Santos", "vanPlateNumber": "XYZ-456"},
    ];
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

    if (response['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response['message'] ?? 'Cargo added successfully!')),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response['message'] ?? 'Failed to add cargo.')),
      );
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
                    'Add Cargo',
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
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          FutureBuilder<List<Map<String, dynamic>>>(
                            future: _fetchWaitingDispatches(),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return const CircularProgressIndicator();
                              }
                              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                                return const Text('No waiting dispatches available.');
                              }

                              final dispatches = snapshot.data!;
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  DropdownButtonFormField<int>(
                                    decoration: const InputDecoration(labelText: 'Select Dispatch'),
                                    items: dispatches.map((dispatch) {
                                      return DropdownMenuItem<int>(
                                        value: dispatch['dispatchId'] as int,
                                        child: Text(
                                          'Driver: ${dispatch['driverName']}, Van: ${dispatch['vanPlateNumber']}',
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedDispatchId = value;
                                        final selectedDispatch = dispatches.firstWhere(
                                              (dispatch) => dispatch['dispatchId'] == value,
                                        );
                                        _selectedDriverName = selectedDispatch['driverName'];
                                        _selectedPlateNumber = selectedDispatch['vanPlateNumber'];
                                      });
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Driver Name: ${_selectedDriverName ?? 'Not selected'}',
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  Text(
                                    'Plate Number: ${_selectedPlateNumber ?? 'Not selected'}',
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 16),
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
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _addCargo,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colorBlue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: 2,
                              ),
                              child: const Text('Add Cargo', style: TextStyle(fontSize: 16)),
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
