import 'package:flutter/material.dart';
import 'package:vango2/service/fare_service.dart' show FareService;

// Color palette (reuse from main_dashboard.dart)
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class EditFarePage extends StatefulWidget {
  final Map<String, dynamic> fare;
  final VoidCallback onSave;

  const EditFarePage({
    super.key,
    required this.fare,
    required this.onSave,
  });

  @override
  State<EditFarePage> createState() => _EditFarePageState();
}

class _EditFarePageState extends State<EditFarePage> {
  late TextEditingController destinationController;
  late TextEditingController categoryController;
  late TextEditingController fareController;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    destinationController =
        TextEditingController(text: widget.fare['destination']);
    categoryController =
        TextEditingController(text: widget.fare['category']);
    fareController =
        TextEditingController(text: widget.fare['fare'].toString());
  }

  Future<void> _saveFare() async {
    setState(() => isLoading = true);

    try {
      await FareService.updateFare(
        id: widget.fare['id'], // Pass as int, not String
        destination: destinationController.text.trim(),
        category: categoryController.text.trim(),
        fare: double.tryParse(fareController.text.trim()) ?? 0,
      );

      widget.onSave();

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Fare updated successfully")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Error: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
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
            padding:
            const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'Edit Fare',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(24),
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
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextField(
                              controller: destinationController,
                              decoration: const InputDecoration(
                                  labelText: 'Destination'),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: categoryController,
                              decoration:
                              const InputDecoration(labelText: 'Category'),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: fareController,
                              keyboardType: TextInputType.number,
                              decoration:
                              const InputDecoration(labelText: 'Fare'),
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: colorBlue,
                                  foregroundColor: Colors.white,
                                  padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: isLoading ? null : _saveFare,
                                child: isLoading
                                    ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                                    : const Text(
                                  'Save',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                              ),
                            ),
                          ],
                        ),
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