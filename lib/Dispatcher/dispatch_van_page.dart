import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vango2/service/dispatch_service.dart'; // ✅ Correct import

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class DispatchVanPage extends StatefulWidget {
  final int dispatchId;
  final int terminalId;

  const DispatchVanPage({
    super.key,
    required this.terminalId,
    required this.dispatchId,
  });

  @override
  State<DispatchVanPage> createState() => _DispatchVanPageState();
}

class _DispatchVanPageState extends State<DispatchVanPage> {
  final _formKey = GlobalKey<FormState>();
  final _departureTime = TextEditingController();
  final _maleQty = TextEditingController();
  final _femaleQty = TextEditingController();
  final _ticketNum = TextEditingController();

  @override
  void initState() {
    super.initState();
    _departureTime.text = DateFormat('HH:mm').format(DateTime.now());
  }

  Future<void> _updateDispatch() async {
    if (!_formKey.currentState!.validate()) return;

    final result = await DispatchService.updateDispatch(
      dispatchId: widget.dispatchId,
      departure: _departureTime.text,
      maleQuantity: int.parse(_maleQty.text),
      femaleQuantity: int.parse(_femaleQty.text),
      ticketNum: _ticketNum.text,
    );

    final success = result["success"] == true;
    final message = result["message"] ?? "Unknown error";

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

    if (success) Navigator.pop(context, true);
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
                const Text(
                  'Edit Dispatch',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 28,
                  ),
                ),
                const SizedBox(height: 20),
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
                    child: Form(
                      key: _formKey,
                      child: ListView(
                        children: [
                          TextFormField(
                            controller: _departureTime,
                            decoration:
                            const InputDecoration(labelText: "Departure Time (HH:mm)"),
                            validator: (v) =>
                            v == null || v.isEmpty ? "Enter departure time" : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _maleQty,
                            decoration:
                            const InputDecoration(labelText: "Male Quantity"),
                            keyboardType: TextInputType.number,
                            validator: (v) =>
                            v == null || v.isEmpty ? "Enter male quantity" : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _femaleQty,
                            decoration:
                            const InputDecoration(labelText: "Female Quantity"),
                            keyboardType: TextInputType.number,
                            validator: (v) =>
                            v == null || v.isEmpty ? "Enter female quantity" : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _ticketNum,
                            decoration:
                            const InputDecoration(labelText: "Ticket Number"),
                            validator: (v) =>
                            v == null || v.isEmpty ? "Enter ticket number" : null,
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: _updateDispatch,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorBlue,
                              padding:
                              const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              "Update Dispatch",
                              style: TextStyle(color: Colors.white, fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
