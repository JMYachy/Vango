import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vango2/service/register_driver_van_service.dart' show RegisterDriverVanService;

import '../MainDashboard/main_dashboard.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class RegisterDriverAndVanPage extends StatefulWidget {
  final String managerUsername;

  const RegisterDriverAndVanPage({super.key, required this.managerUsername});

  @override
  State<RegisterDriverAndVanPage> createState() => _RegisterDriverAndVanPageState();
}

class _RegisterDriverAndVanPageState extends State<RegisterDriverAndVanPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _firstnameController = TextEditingController();
  final TextEditingController _middlenameController = TextEditingController();
  final TextEditingController _lastnameController = TextEditingController();

  String? _selectedCooperative;
  int? _selectedTerminal;

  // Dummy data for dropdowns
  final List<String> _cooperatives = ['Coop1', 'Coop2', 'Coop3'];
  final List<Map<String, dynamic>> _terminals = [
    {'id': 1, 'name': 'Terminal 1'},
    {'id': 2, 'name': 'Terminal 2'},
    {'id': 3, 'name': 'Terminal 3'},
  ];

  bool _loading = false;

  // Image files
  File? _licenseImage, _plateImage, _orImage, _crImage, _quantityImage, _membershipIdImage;

  Future<void> _pickImage(Function(File) onImagePicked) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.camera);
    if (picked != null) {
      onImagePicked(File(picked.path));
    }
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final success = await RegisterDriverVanService.registerDriverVan(
      fields: {
        'username': _usernameController.text,
        'password': _passwordController.text,
        'firstname': _firstnameController.text,
        'middlename': _middlenameController.text,
        'lastname': _lastnameController.text,
        'cooperative': _selectedCooperative ?? '',
        'terminalId': _selectedTerminal?.toString() ?? '',
      },
      files: {
        if (_licenseImage != null) 'licenseNumber': _licenseImage!,
        if (_plateImage != null) 'plateNumber': _plateImage!,
        if (_orImage != null) 'orNumber': _orImage!,
        if (_crImage != null) 'crNumber': _crImage!,
        if (_quantityImage != null) 'quantity': _quantityImage!,
        if (_membershipIdImage != null) 'membershipIdNumber': _membershipIdImage!,
      },
    );

    setState(() => _loading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'Membership request submitted successfully' : 'Submission failed'),
      ),
    );
  }

  Widget _buildCameraField({
    required String label,
    required File? image,
    required Function(File) onPick,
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
                child: Container(
                  height: 40,
                  alignment: Alignment.centerLeft,
                  child: image == null
                      ? const Text('No image selected', style: TextStyle(color: Colors.grey))
                      : const SizedBox.shrink(),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.camera_alt, color: colorBlue),
                onPressed: () => _pickImage(onPick),
                tooltip: 'Capture $label',
              ),
            ],
          ),
          if (image != null)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Container(
                height: 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: colorBlue, width: 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Image.file(image, fit: BoxFit.cover),
              ),
            ),
        ],
      ),
    );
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
          child: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        'Register Driver and Van',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 28,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(20),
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
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _usernameController,
                              decoration: const InputDecoration(labelText: 'Username'),
                              validator: (value) => value!.isEmpty ? 'Please enter a username' : null,
                            ),
                            TextFormField(
                              controller: _passwordController,
                              decoration: const InputDecoration(labelText: 'Password'),
                              obscureText: true,
                              validator: (value) => value!.isEmpty ? 'Please enter a password' : null,
                            ),
                            TextFormField(
                              controller: _firstnameController,
                              decoration: const InputDecoration(labelText: 'First Name'),
                              validator: (value) => value!.isEmpty ? 'Please enter a first name' : null,
                            ),
                            TextFormField(
                              controller: _middlenameController,
                              decoration: const InputDecoration(labelText: 'Middle Name'),
                            ),
                            TextFormField(
                              controller: _lastnameController,
                              decoration: const InputDecoration(labelText: 'Last Name'),
                              validator: (value) => value!.isEmpty ? 'Please enter a last name' : null,
                            ),
                            _buildCameraField(
                              label: 'License Number',
                              image: _licenseImage,
                              onPick: (file) => setState(() => _licenseImage = file),
                            ),
                            _buildCameraField(
                              label: 'Van Plate Number',
                              image: _plateImage,
                              onPick: (file) => setState(() => _plateImage = file),
                            ),
                            _buildCameraField(
                              label: 'OR Number',
                              image: _orImage,
                              onPick: (file) => setState(() => _orImage = file),
                            ),
                            _buildCameraField(
                              label: 'CR Number',
                              image: _crImage,
                              onPick: (file) => setState(() => _crImage = file),
                            ),
                            _buildCameraField(
                              label: 'Van Quantity',
                              image: _quantityImage,
                              onPick: (file) => setState(() => _quantityImage = file),
                            ),
                            _buildCameraField(
                              label: 'Membership ID Number',
                              image: _membershipIdImage,
                              onPick: (file) => setState(() => _membershipIdImage = file),
                            ),
                            DropdownButtonFormField<String>(
                              value: _selectedCooperative,
                              hint: const Text('Select Cooperative'),
                              items: _cooperatives
                                  .map((cooperative) => DropdownMenuItem(
                                value: cooperative,
                                child: Text(cooperative),
                              ))
                                  .toList(),
                              onChanged: (value) => setState(() => _selectedCooperative = value),
                              decoration: const InputDecoration(labelText: 'Cooperative'),
                              validator: (value) =>
                              value == null ? 'Please select a cooperative' : null,
                            ),
                            DropdownButtonFormField<int>(
                              value: _selectedTerminal,
                              hint: const Text('Select Terminal to send request'),
                              items: _terminals
                                  .map((terminal) => DropdownMenuItem(
                                value: terminal['id'] as int,
                                child: Text(terminal['name'] as String),
                              ))
                                  .toList(),
                              onChanged: (value) => setState(() => _selectedTerminal = value),
                              decoration: const InputDecoration(labelText: 'Terminal'),
                              validator: (value) =>
                              value == null ? 'Please select a terminal' : null,
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: colorBlue,
                                  foregroundColor: Colors.white,
                                  textStyle: const TextStyle(fontSize: 20),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                ),
                                onPressed: _loading ? null : _submitRequest,
                                child: const Text('Submit Request'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
