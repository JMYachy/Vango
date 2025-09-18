import 'package:flutter/material.dart';
import 'package:vango2/service/rental_service.dart' show RentalService;

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class AddEditRentalPage extends StatelessWidget {
  final Map<String, dynamic>? rental;
  final VoidCallback onSave;
  final int commuterId;

  const AddEditRentalPage({
    super.key,
    this.rental,
    required this.onSave,
    required this.commuterId,
  });

  Future<void> _saveRentalOnline(
      BuildContext context,
      String destination,
      String contact,
      int quantity,
      String dateNeed,
      int days,
      ) async {
    final result = await RentalService.addRental(
      commuterId: commuterId,
      customerContact: contact,
      destination: destination,
      quantity: quantity,
      dateNeed: dateNeed,
      days: days,
    );

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Rental request saved successfully")),
      );
      onSave();
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? "Failed to save rental")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextEditingController destinationController =
    TextEditingController(text: rental?['destination']);
    final TextEditingController contactController =
    TextEditingController(text: rental?['customerContact']);
    final TextEditingController quantityController =
    TextEditingController(text: rental?['quantity']?.toString());
    final TextEditingController dateNeedController =
    TextEditingController(text: rental?['dateNeed']);
    final TextEditingController daysController =
    TextEditingController(text: rental?['days']?.toString());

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
            padding:
            const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    rental == null
                        ? 'Add Rental Request'
                        : 'Edit Rental Request',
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
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          TextField(
                            controller: destinationController,
                            decoration: const InputDecoration(
                                labelText: 'Destination'),
                          ),
                          TextField(
                            controller: contactController,
                            decoration:
                            const InputDecoration(labelText: 'Contact'),
                          ),
                          TextField(
                            controller: quantityController,
                            decoration:
                            const InputDecoration(labelText: 'Quantity'),
                            keyboardType: TextInputType.number,
                          ),
                          TextField(
                            controller: dateNeedController,
                            decoration:
                            const InputDecoration(labelText: 'Date Needed'),
                          ),
                          TextField(
                            controller: daysController,
                            decoration: const InputDecoration(labelText: 'Days'),
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colorBlue,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: () async {
                                await _saveRentalOnline(
                                  context,
                                  destinationController.text,
                                  contactController.text,
                                  int.tryParse(quantityController.text) ?? 0,
                                  dateNeedController.text,
                                  int.tryParse(daysController.text) ?? 0,
                                );
                              },
                              child: const Text(
                                'Save',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white),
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
