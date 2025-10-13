import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vango2/service/van_service.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class AddVanPage extends StatefulWidget {
  final int terminalId;
  final String terminalName;

  const AddVanPage({
    super.key,
    required this.terminalId,
    required this.terminalName,
  });

  @override
  State<AddVanPage> createState() => _AddVanPageState();
}

class _AddVanPageState extends State<AddVanPage> {
  final _formKey = GlobalKey<FormState>();

  // NEW: plate number as text
  final TextEditingController _plateNumController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  List<Map<String, dynamic>> _cooperatives = [];
  int? _selectedCooperativeId;

  // Keep OR/CR as photos
  File? _orNumImage;
  File? _crNumImage;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchCooperatives();
  }

  Future<void> _fetchCooperatives() async {
    try {
      final data = await VanService.fetchCooperatives();
      setState(() => _cooperatives = data);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error loading cooperatives: $e")));
    }
  }

  Map<String, dynamic>? get _selectedCoop {
    final id = _selectedCooperativeId;
    if (id == null) return null;
    return _cooperatives.firstWhere(
          (c) => (int.tryParse(c['cooperativeId'].toString()) ?? 0) == id,
      orElse: () => {},
    );
  }

  Future<void> _pickImage(void Function(File) onPick) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
      maxWidth: 1280,
    );
    if (picked != null) onPick(File(picked.path));
  }

  Widget _buildImageField({
    required String label,
    required File? image,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      image == null ? 'No image selected' : 'Image captured',
                      style: TextStyle(color: image == null ? Colors.grey : Colors.black87),
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.camera_alt, color: colorBlue),
                onPressed: onTap,
                tooltip: 'Capture $label',
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: colorBlue, width: 1),
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[200],
              ),
              child: image != null
                  ? Image.file(image, fit: BoxFit.cover)
                  : const Center(child: Icon(Icons.image, color: Colors.grey, size: 40)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addVan() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCooperativeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cooperative is required")),
      );
      return;
    }

    final qty = int.tryParse(_quantityController.text.trim());
    if (qty == null || qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Quantity must be a positive number")),
      );
      return;
    }

    if (_orNumImage == null || _crNumImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please capture both OR and CR images")),
      );
      return;
    }

    final coopName = (_selectedCoop?['name'] ?? '').toString();

    setState(() => _isLoading = true);
    try {
      final resp = await VanService.addVanWithFiles(
        // fields to send (plate number now text!)
        fields: {
          'plateNum': _plateNumController.text.trim(),
          'cooperative': coopName,
          'quantity': qty.toString(),
          'terminalId': widget.terminalId.toString(),
          'status': 'Active',
        },
        // files to send (ONLY OR & CR)
        files: {
          'ORNumImage': _orNumImage!,
          'CRNumImage': _crNumImage!,
        },
      );

      if (!mounted) return;

      final success = resp['success'] == true;
      final message =
      (resp['message'] ?? (success ? 'Van added' : 'Failed to add van')).toString();

      if (success) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error adding van: $e")),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
                const Padding(
                  padding: EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'Add Van',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 28),
                  ),
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(20),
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
                          // NEW: Plate number text field
                          TextFormField(
                            controller: _plateNumController,
                            decoration: const InputDecoration(labelText: 'Plate Number'),
                            validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Plate Number is required' : null,
                          ),
                          const SizedBox(height: 16),

                          _buildImageField(
                            label: 'OR Number (Photo)',
                            image: _orNumImage,
                            onTap: () => _pickImage((f) => setState(() => _orNumImage = f)),
                          ),
                          _buildImageField(
                            label: 'CR Number (Photo)',
                            image: _crNumImage,
                            onTap: () => _pickImage((f) => setState(() => _crNumImage = f)),
                          ),

                          DropdownButtonFormField<int>(
                            value: _selectedCooperativeId,
                            items: _cooperatives.map((c) {
                              final id = int.tryParse(c['cooperativeId'].toString()) ?? 0;
                              final name = (c['name'] ?? '').toString();
                              return DropdownMenuItem<int>(value: id, child: Text(name));
                            }).toList(),
                            onChanged: (v) => setState(() => _selectedCooperativeId = v),
                            decoration: const InputDecoration(labelText: 'Cooperative'),
                            validator: (v) => v == null ? 'Cooperative is required' : null,
                          ),
                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _quantityController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Passenger Count'),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Quantity is required'
                                : null,
                          ),
                          const SizedBox(height: 32),

                          ElevatedButton(
                            onPressed: _isLoading ? null : _addVan,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorBlue,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text('Add Van',
                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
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
