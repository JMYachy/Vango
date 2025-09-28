import 'package:flutter/material.dart';
import 'package:vango2/service/commuter_registration_service.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class RegisterCommuterPage extends StatefulWidget {
  const RegisterCommuterPage({super.key});

  @override
  State<RegisterCommuterPage> createState() => _RegisterCommuterPageState();
}

class _RegisterCommuterPageState extends State<RegisterCommuterPage> {
  final _formKey = GlobalKey<FormState>();

  String? _username,
      _password,
      _firstname,
      _middlename,
      _lastname,
      _gender,
      _birthdate,
      _address,
      _contactNumber,
      _email;

  Future<void> _registerCommuter() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final success = await CommuterRegistrationService.registerCommuter(
        username: _username!,
        password: _password!,
        firstname: _firstname!,
        middlename: _middlename,
        lastname: _lastname!,
        gender: _gender!,
        birthdate: _birthdate,
        address: _address,
        contactNumber: _contactNumber,
        email: _email,
      );

      if (success) {
        if (!mounted) return;
        Navigator.pop(context);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('❌ Registration failed')),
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
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset("assets/images/VanGo.png", height: 200),
                  const SizedBox(height: 24),
                  TextFormField(
                    decoration: _input("Username"),
                    validator: (v) =>
                    v!.isEmpty ? 'Username is required' : null,
                    onSaved: (v) => _username = v,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: _input("Password"),
                    obscureText: true,
                    validator: (v) =>
                    v!.isEmpty ? 'Password is required' : null,
                    onSaved: (v) => _password = v,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: _input("First Name"),
                    validator: (v) =>
                    v!.isEmpty ? 'First name is required' : null,
                    onSaved: (v) => _firstname = v,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: _input("Middle Name"),
                    onSaved: (v) => _middlename = v,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: _input("Last Name"),
                    validator: (v) =>
                    v!.isEmpty ? 'Last name is required' : null,
                    onSaved: (v) => _lastname = v,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text("Gender:"),
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text("Male"),
                          value: "Male",
                          groupValue: _gender,
                          onChanged: (v) => setState(() => _gender = v),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text("Female"),
                          value: "Female",
                          groupValue: _gender,
                          onChanged: (v) => setState(() => _gender = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: _input("Birthdate (YYYY-MM-DD)"),
                    onSaved: (v) => _birthdate = v,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: _input("Address"),
                    onSaved: (v) => _address = v,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: _input("Contact Number"),
                    onSaved: (v) => _contactNumber = v,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: _input("Email"),
                    onSaved: (v) => _email = v,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _registerCommuter,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text("Register",
                          style: TextStyle(fontSize: 18)),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _input(String label) => InputDecoration(
    labelText: label,
    border: OutlineInputBorder(
      borderSide: const BorderSide(color: colorBlue),
      borderRadius: BorderRadius.circular(8),
    ),
    filled: true,
    fillColor: Colors.white.withOpacity(0.9),
  );
}
