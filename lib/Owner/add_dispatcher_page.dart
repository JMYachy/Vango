import 'package:flutter/material.dart';
import 'package:vango2/service/dispatcher_service.dart' show DispatcherService;

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class AddDispatcherPage extends StatefulWidget {
  final int terminalId;

  const AddDispatcherPage({super.key, required this.terminalId});

  @override
  State<AddDispatcherPage> createState() => _AddDispatcherPageState();
}

class _AddDispatcherPageState extends State<AddDispatcherPage> {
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
  String? _selectedGender;

  Future<void> _addDispatcher() async {
    if (_formKey.currentState!.validate()) {
      final dispatcherData = {
        "username": _usernameController.text.trim(),
        "password": _passwordController.text,
        "firstname": _firstnameController.text.trim(),
        "middlename": _middlenameController.text.trim(),
        "lastname": _lastnameController.text.trim(),
        "gender": _selectedGender ?? '',
        "birthdate": _birthdateController.text.trim(),
        "address": _addressController.text.trim(),
        "contactNumber": _contactNumberController.text.trim(),
        "email": _emailController.text.trim(),
        "terminalId": widget.terminalId.toString(),
        "status": "Active",
        "role": "Dispatcher",
      };

      try {
        final result = await DispatcherService.addDispatcher(dispatcherData);
        final bool success = result['success'] == true;

        if (success) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("✅ Dispatcher added successfully")),
          );
          Navigator.pop(context, true);
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(
                "❌ Failed to add dispatcher: ${result['message'] ?? ''}"
            )),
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
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'Add Dispatcher',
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
                            decoration: const InputDecoration(labelText: 'Username'),
                            validator: (v) => v!.isEmpty ? 'Username is required' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _passwordController,
                            decoration: const InputDecoration(labelText: 'Password'),
                            obscureText: true,
                            validator: (v) => v!.isEmpty ? 'Password is required' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _firstnameController,
                            decoration: const InputDecoration(labelText: 'First Name'),
                            validator: (v) => v!.isEmpty ? 'First name is required' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _middlenameController,
                            decoration: const InputDecoration(labelText: 'Middle Name'),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _lastnameController,
                            decoration: const InputDecoration(labelText: 'Last Name'),
                            validator: (v) => v!.isEmpty ? 'Last name is required' : null,
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            value: _selectedGender,
                            items: const [
                              DropdownMenuItem(value: "Male", child: Text("Male")),
                              DropdownMenuItem(value: "Female", child: Text("Female")),
                            ],
                            onChanged: (val) => setState(() => _selectedGender = val),
                            decoration: const InputDecoration(labelText: 'Gender'),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _birthdateController,
                            decoration: const InputDecoration(labelText: 'Birthdate (YYYY-MM-DD)'),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _addressController,
                            decoration: const InputDecoration(labelText: 'Address'),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _contactNumberController,
                            decoration: const InputDecoration(labelText: 'Contact Number'),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _emailController,
                            decoration: const InputDecoration(labelText: 'Email'),
                          ),
                          const SizedBox(height: 32),
                          ElevatedButton(
                            onPressed: _addDispatcher,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorBlue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text(
                              'Add Dispatcher',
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
