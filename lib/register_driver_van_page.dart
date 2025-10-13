import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vango2/service/register_driver_van_service.dart';
import 'package:vango2/service/terminal_service.dart';
import 'package:vango2/service/cooperative_service.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class RegisterDriverAndVanPage extends StatefulWidget {
  final String managerUsername;

  const RegisterDriverAndVanPage({super.key, required this.managerUsername});

  @override
  State<RegisterDriverAndVanPage> createState() =>
      _RegisterDriverAndVanPageState();
}

class _RegisterDriverAndVanPageState extends State<RegisterDriverAndVanPage> {
  final _formKey = GlobalKey<FormState>();

  // Text controllers
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _firstnameController = TextEditingController();
  final _middlenameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _plateNumController = TextEditingController();
  final _quantityController = TextEditingController();

  int? _selectedTerminalId;
  int? _selectedCoopId;

  List<Map<String, dynamic>> _terminals = [];
  List<Map<String, dynamic>> _cooperatives = [];

  bool _loading = false;

  // Image files
  File? _licenseImage, _orImage, _crImage, _membershipIdImage;

  @override
  void initState() {
    super.initState();
    _fetchTerminals();
  }

  Future<void> _fetchTerminals() async {
    try {
      final list = await TerminalService.getTerminals();
      setState(() => _terminals = list);
    } catch (e) {
      _snack("Failed to load terminals: $e");
    }
  }

  Future<void> _fetchCoops(int terminalId) async {
    try {
      final list =
      await CooperativeService.getCooperativesByTerminal(terminalId);
      setState(() {
        _cooperatives = list;
        _selectedCoopId = null;
      });
    } catch (e) {
      _snack("Failed to load cooperatives: $e");
    }
  }

  Future<void> _pickImage(void Function(File) onPick) async {
    final picker = ImagePicker();
    final picked =
    await picker.pickImage(source: ImageSource.camera, imageQuality: 80);
    if (picked != null) onPick(File(picked.path));
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTerminalId == null) {
      return _snack("Please select a terminal");
    }
    if (_selectedCoopId == null) {
      return _snack("Please select a cooperative");
    }
    if (_licenseImage == null) {
      return _snack("License photo is required");
    }
    if (_membershipIdImage == null) {
      return _snack("Membership ID photo is required");
    }

    setState(() => _loading = true);

    final coopName = _cooperatives
        .firstWhere((c) => c['cooperativeId'] == _selectedCoopId)['name'];

    final success = await RegisterDriverVanService.registerDriverVan(
      fields: {
        'username': _usernameController.text,
        'password': _passwordController.text,
        'firstname': _firstnameController.text,
        'middlename': _middlenameController.text,
        'lastname': _lastnameController.text,
        'terminalId': _selectedTerminalId.toString(),
        'cooperative': coopName,
        'plateNum': _plateNumController.text,
        'quantity': _quantityController.text,
      },
      files: {
        'licenseNumber': _licenseImage!, // ✅ required
        'membershipIdNumber': _membershipIdImage!, // ✅ required
        if (_orImage != null) 'orNumber': _orImage!,
        if (_crImage != null) 'crNumber': _crImage!,
      },
    );

    setState(() => _loading = false);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success
            ? 'Request submitted successfully'
            : 'Submission failed'),
      ),
    );

    if (success) Navigator.pop(context, true);
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget _buildImageField(
      String label, File? image, void Function(File) onPick) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 16)),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 40,
                    alignment: Alignment.centerLeft,
                    child: image == null
                        ? const Text('No image selected',
                        style: TextStyle(color: Colors.grey))
                        : const SizedBox.shrink(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.camera_alt, color: colorBlue),
                  onPressed: () => _pickImage(onPick),
                ),
              ],
            ),
            if (image != null)
              Container(
                margin: const EdgeInsets.only(top: 8),
                height: 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: colorBlue),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Image.file(image, fit: BoxFit.cover),
              ),
          ]),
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const Text(
                    'Register Driver and Van',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                            color: Colors.black12,
                            blurRadius: 8,
                            offset: Offset(0, 4))
                      ],
                    ),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _usernameController,
                          decoration:
                          const InputDecoration(labelText: 'Username'),
                          validator: (v) =>
                          v!.isEmpty ? 'Enter username' : null,
                        ),
                        TextFormField(
                          controller: _passwordController,
                          decoration:
                          const InputDecoration(labelText: 'Password'),
                          obscureText: true,
                          validator: (v) =>
                          v!.isEmpty ? 'Enter password' : null,
                        ),
                        TextFormField(
                          controller: _firstnameController,
                          decoration:
                          const InputDecoration(labelText: 'First Name'),
                          validator: (v) =>
                          v!.isEmpty ? 'Enter first name' : null,
                        ),
                        TextFormField(
                          controller: _middlenameController,
                          decoration:
                          const InputDecoration(labelText: 'Middle Name'),
                        ),
                        TextFormField(
                          controller: _lastnameController,
                          decoration:
                          const InputDecoration(labelText: 'Last Name'),
                          validator: (v) =>
                          v!.isEmpty ? 'Enter last name' : null,
                        ),
                        const SizedBox(height: 16),
                        _buildImageField(
                            'License (Photo)', _licenseImage,
                                (f) => setState(() => _licenseImage = f)),
                        _buildImageField(
                            'Membership ID (Photo)', _membershipIdImage,
                                (f) =>
                                setState(() => _membershipIdImage = f)),
                        TextFormField(
                          controller: _plateNumController,
                          decoration: const InputDecoration(
                              labelText: 'Van Plate Number'),
                          validator: (v) =>
                          v!.isEmpty ? 'Enter plate number' : null,
                        ),
                        TextFormField(
                          controller: _quantityController,
                          decoration:
                          const InputDecoration(labelText: 'Quantity'),
                          keyboardType: TextInputType.number,
                          validator: (v) =>
                          v!.isEmpty ? 'Enter quantity' : null,
                        ),
                        _buildImageField('OR Number (Photo)', _orImage,
                                (f) => setState(() => _orImage = f)),
                        _buildImageField('CR Number (Photo)', _crImage,
                                (f) => setState(() => _crImage = f)),
                        DropdownButtonFormField<int>(
                          value: _selectedTerminalId,
                          hint: const Text('Select Terminal'),
                          items: _terminals
                              .map((t) => DropdownMenuItem<int>(
                              value: t['terminalId'] as int,
                              child:
                              Text(t['terminalName'] as String)))
                              .toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedTerminalId = val;
                            });
                            if (val != null) {
                              _fetchCoops(val);
                            }
                          },
                          validator: (v) =>
                          v == null ? 'Select terminal' : null,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<int>(
                          value: _selectedCoopId,
                          hint: const Text('Select Cooperative'),
                          items: _cooperatives
                              .map((c) => DropdownMenuItem<int>(
                              value: c['cooperativeId'] as int,
                              child: Text(c['name'] as String)))
                              .toList(),
                          onChanged: (val) =>
                              setState(() => _selectedCoopId = val),
                          validator: (v) =>
                          v == null ? 'Select cooperative' : null,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _loading ? null : _submitRequest,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorBlue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 32),
                          ),
                          child: _loading
                              ? const CircularProgressIndicator(
                              color: Colors.white)
                              : const Text('Submit Request'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
