import 'package:flutter/material.dart';
import 'package:vango2/service/manager_service.dart' show ManagerService;

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class AddManagerPage extends StatefulWidget {
  final int terminalId;

  const AddManagerPage({super.key, required this.terminalId});

  @override
  State<AddManagerPage> createState() => _AddManagerPageState();
}

class _AddManagerPageState extends State<AddManagerPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _firstnameController = TextEditingController();
  final _middlenameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _birthdateController = TextEditingController();
  final _addressController = TextEditingController();
  final _contactNumberController = TextEditingController();
  final _emailController = TextEditingController();

  String? _selectedGender; // ✅ store radio selection

  Future<void> _addManager() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedGender == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select a gender")),
        );
        return;
      }

      final managerData = {
        "username": _usernameController.text.trim(),
        "password": _passwordController.text,
        "role": "manager",
        "firstname": _firstnameController.text.trim(),
        "middlename": _middlenameController.text.trim(),
        "lastname": _lastnameController.text.trim(),
        "gender": _selectedGender!, // ✅ radio value
        "birthdate": _birthdateController.text.trim(),
        "address": _addressController.text.trim(),
        "contactNumber": _contactNumberController.text.trim(),
        "email": _emailController.text.trim(),
        "terminalId": widget.terminalId.toString(),
        "status": "Active",
      };

      try {
        final result = await ManagerService.addManager(managerData);
        final bool success = result['success'] == true;

        if (success) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("✅ Manager added successfully")),
          );
          Navigator.pop(context, true);
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("❌ Failed: ${result['message'] ?? ''}")),
          );
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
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
            colors: [colorEmerald, colorBlue, colorLightBlue],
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
                    'Add Manager',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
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
                      child: ListView(
                        children: [
                          TextFormField(
                            controller: _usernameController,
                            decoration:
                            const InputDecoration(labelText: 'Username'),
                            validator: (value) =>
                            value!.isEmpty ? 'Username is required' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _passwordController,
                            decoration:
                            const InputDecoration(labelText: 'Password'),
                            obscureText: true,
                            validator: (value) =>
                            value!.isEmpty ? 'Password is required' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _firstnameController,
                            decoration:
                            const InputDecoration(labelText: 'First Name'),
                            validator: (value) =>
                            value!.isEmpty ? 'First name is required' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _middlenameController,
                            decoration:
                            const InputDecoration(labelText: 'Middle Name'),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _lastnameController,
                            decoration:
                            const InputDecoration(labelText: 'Last Name'),
                            validator: (value) =>
                            value!.isEmpty ? 'Last name is required' : null,
                          ),
                          const SizedBox(height: 16),

                          // ✅ Gender Radio Buttons
                          const Text("Gender",
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          Row(
                            children: [
                              Expanded(
                                child: RadioListTile<String>(
                                  title: const Text("Male"),
                                  value: "Male",
                                  groupValue: _selectedGender,
                                  onChanged: (val) {
                                    setState(() => _selectedGender = val);
                                  },
                                ),
                              ),
                              Expanded(
                                child: RadioListTile<String>(
                                  title: const Text("Female"),
                                  value: "Female",
                                  groupValue: _selectedGender,
                                  onChanged: (val) {
                                    setState(() => _selectedGender = val);
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _birthdateController,
                            decoration: const InputDecoration(
                                labelText: 'Birthdate (YYYY-MM-DD)'),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _addressController,
                            decoration:
                            const InputDecoration(labelText: 'Address'),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _contactNumberController,
                            decoration: const InputDecoration(
                                labelText: 'Contact Number'),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _emailController,
                            decoration:
                            const InputDecoration(labelText: 'Email'),
                          ),
                          const SizedBox(height: 32),
                          ElevatedButton(
                            onPressed: _addManager,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorBlue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding:
                              const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text(
                              'Add Manager',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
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
