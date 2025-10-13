import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../service/register_terminal_service.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class RegisterTerminalPage extends StatefulWidget {
  const RegisterTerminalPage({super.key});

  @override
  State<RegisterTerminalPage> createState() => _RegisterTerminalPageState();
}

class _RegisterTerminalPageState extends State<RegisterTerminalPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _terminalNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _firstnameController = TextEditingController();
  final TextEditingController _middlenameController = TextEditingController();
  final TextEditingController _lastnameController = TextEditingController();
  final TextEditingController _birthdateController = TextEditingController();
  final TextEditingController _ownerAddressController = TextEditingController();
  final TextEditingController _contactNumberController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _permitDateController = TextEditingController();

  String? _selectedGender;
  File? _businessPermitImage;
  bool _isLoading = false;

  Future<void> _pickBusinessPermitImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.camera);
    if (picked != null) {
      setState(() {
        _businessPermitImage = File(picked.path);
      });
    }
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        controller.text = picked.toIso8601String().split("T").first;
      });
    }
  }

  Future<void> _registerTerminal() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedGender == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a gender.')),
        );
        return;
      }

      if (_birthdateController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a birthdate.')),
        );
        return;
      }

      // ✅ AGE VALIDATION: must be at least 18
      final birthDate = DateTime.tryParse(_birthdateController.text);
      if (birthDate != null) {
        final now = DateTime.now();
        int age = now.year - birthDate.year;
        if (now.month < birthDate.month ||
            (now.month == birthDate.month && now.day < birthDate.day)) {
          age--;
        }

        if (age < 18) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('You must be at least 18 years old.')),
          );
          return;
        }
      }

      if (_businessPermitImage == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please capture the business permit image.')),
        );
        return;
      }

      setState(() => _isLoading = true);

      final result = await RegisterTerminalService.registerTerminal(
        terminalName: _terminalNameController.text,
        address: _addressController.text,
        businessPermitImage: _businessPermitImage!,
        username: _usernameController.text,
        password: _passwordController.text,
        firstname: _firstnameController.text,
        middlename: _middlenameController.text,
        lastname: _lastnameController.text,
        gender: _selectedGender!,
        birthdate: _birthdateController.text,
        ownerAddress: _ownerAddressController.text,
        contactNumber: _contactNumberController.text,
        email: _emailController.text,
        dateOfBusinessPermitRegistration: _permitDateController.text,
      );

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Unknown response')),
      );

      if (result['status'] == 'success') {
        Navigator.pop(context);
      }
    }
  }

  Widget _buildBusinessPermitImageField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Business Permit', style: TextStyle(fontSize: 16)),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 40,
                  alignment: Alignment.centerLeft,
                  child: _businessPermitImage == null
                      ? const Text('No image selected', style: TextStyle(color: Colors.grey))
                      : const SizedBox.shrink(),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.camera_alt, color: colorBlue),
                onPressed: _pickBusinessPermitImage,
                tooltip: 'Capture Business Permit',
              ),
            ],
          ),
          if (_businessPermitImage != null)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Container(
                height: 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: colorBlue, width: 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Image.file(_businessPermitImage!, fit: BoxFit.cover),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGenderSelection() {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Gender", style: TextStyle(fontSize: 16)),
          Row(
            children: [
              Expanded(
                child: RadioListTile<String>(
                  title: const Text("Male"),
                  value: "Male",
                  groupValue: _selectedGender,
                  onChanged: (value) {
                    setState(() => _selectedGender = value);
                  },
                ),
              ),
              Expanded(
                child: RadioListTile<String>(
                  title: const Text("Female"),
                  value: "Female",
                  groupValue: _selectedGender,
                  onChanged: (value) {
                    setState(() => _selectedGender = value);
                  },
                ),
              ),
            ],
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
            colors: [colorEmerald, colorBlue, colorLightBlue],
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
                        'Register Terminal',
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
                          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _terminalNameController,
                              decoration: const InputDecoration(labelText: 'Terminal Name'),
                              validator: (value) => value!.isEmpty ? 'Enter terminal name' : null,
                            ),
                            TextFormField(
                              controller: _addressController,
                              decoration: const InputDecoration(labelText: 'Address'),
                              validator: (value) => value!.isEmpty ? 'Enter address' : null,
                            ),
                            _buildBusinessPermitImageField(),
                            const SizedBox(height: 16),
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Owner Details', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                            TextFormField(
                              controller: _usernameController,
                              decoration: const InputDecoration(labelText: 'Username'),
                              validator: (value) => value!.isEmpty ? 'Enter username' : null,
                            ),
                            TextFormField(
                              controller: _passwordController,
                              decoration: const InputDecoration(labelText: 'Password'),
                              obscureText: true,
                              validator: (value) => value!.isEmpty ? 'Enter password' : null,
                            ),
                            TextFormField(
                              controller: _firstnameController,
                              decoration: const InputDecoration(labelText: 'First Name'),
                              validator: (value) => value!.isEmpty ? 'Enter first name' : null,
                            ),
                            TextFormField(
                              controller: _middlenameController,
                              decoration: const InputDecoration(labelText: 'Middle Name'),
                            ),
                            TextFormField(
                              controller: _lastnameController,
                              decoration: const InputDecoration(labelText: 'Last Name'),
                              validator: (value) => value!.isEmpty ? 'Enter last name' : null,
                            ),
                            _buildGenderSelection(),
                            TextFormField(
                              controller: _birthdateController,
                              readOnly: true,
                              decoration: InputDecoration(
                                labelText: 'Birthdate',
                                suffixIcon: IconButton(
                                  icon: const Icon(Icons.calendar_today, color: colorBlue),
                                  onPressed: () => _pickDate(_birthdateController),
                                ),
                              ),
                            ),
                            TextFormField(
                              controller: _ownerAddressController,
                              decoration: const InputDecoration(labelText: 'Owner Address'),
                            ),
                            TextFormField(
                              controller: _contactNumberController,
                              decoration: const InputDecoration(labelText: 'Contact Number'),
                            ),
                            TextFormField(
                              controller: _emailController,
                              decoration: const InputDecoration(labelText: 'Email'),
                            ),
                            TextFormField(
                              controller: _permitDateController,
                              readOnly: true,
                              decoration: InputDecoration(
                                labelText: 'Permit Registration Date',
                                suffixIcon: IconButton(
                                  icon: const Icon(Icons.calendar_today, color: colorBlue),
                                  onPressed: () => _pickDate(_permitDateController),
                                ),
                              ),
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
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                ),
                                onPressed: _isLoading ? null : _registerTerminal,
                                child: _isLoading
                                    ? const CircularProgressIndicator(color: Colors.white)
                                    : const Text('Register'),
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
