import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vango2/service/dispatch_service.dart' show DispatchService;


// Color palette (reuse from main_dashboard.dart)
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class DispatchVanPage extends StatefulWidget {
  final int dispatchId;
  final int terminalId;

  const DispatchVanPage({super.key, required this.terminalId, required this.dispatchId});

  @override
  State<DispatchVanPage> createState() => _DispatchVanPageState();
}

class _DispatchVanPageState extends State<DispatchVanPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _departureTimeController = TextEditingController();
  final TextEditingController _maleQuantityController = TextEditingController();
  final TextEditingController _femaleQuantityController = TextEditingController();
  final TextEditingController _ticketNumberController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _departureTimeController.text = DateFormat('HH:mm').format(now);
  }

  Future<void> _updateDispatch() async {
    if (_formKey.currentState!.validate()) {
      final result = await DispatchService.updateDispatch(
        dispatchId: widget.dispatchId,
        departure: _departureTimeController.text,
        maleQuantity: int.parse(_maleQuantityController.text),
        femaleQuantity: int.parse(_femaleQuantityController.text),
        ticketNum: _ticketNumberController.text,
      );

      if (result["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result["message"])),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result["message"])),
        );
      }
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
                    'Edit Dispatch',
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
                    child: Form(
                      key: _formKey,
                      child: ListView(
                        children: [
                          TextFormField(
                            controller: _departureTimeController,
                            decoration: const InputDecoration(labelText: 'Departure Time (HH:mm)'),
                            keyboardType: TextInputType.datetime,
                            validator: (value) =>
                            value == null || value.isEmpty ? 'Please enter departure time' : null,
                          ),
                          TextFormField(
                            controller: _maleQuantityController,
                            decoration: const InputDecoration(labelText: 'Male Quantity'),
                            keyboardType: TextInputType.number,
                            validator: (value) =>
                            value == null || value.isEmpty ? 'Please enter male quantity' : null,
                          ),
                          TextFormField(
                            controller: _femaleQuantityController,
                            decoration: const InputDecoration(labelText: 'Female Quantity'),
                            keyboardType: TextInputType.number,
                            validator: (value) =>
                            value == null || value.isEmpty ? 'Please enter female quantity' : null,
                          ),
                          TextFormField(
                            controller: _ticketNumberController,
                            decoration: const InputDecoration(labelText: 'Ticket Number'),
                            validator: (value) =>
                            value == null || value.isEmpty ? 'Please enter ticket number' : null,
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _updateDispatch,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colorBlue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: 2,
                              ),
                              child: const Text('Update Dispatch', style: TextStyle(fontSize: 16)),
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