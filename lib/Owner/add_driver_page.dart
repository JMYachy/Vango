import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart'; // ✅ for date formatting
import 'package:vango2/service/driver_service.dart';
import 'package:vango2/service/cooperative_service.dart';
import 'package:vango2/service/van_service.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class AddDriverPage extends StatefulWidget {
  final int terminalId;
  const AddDriverPage({super.key, required this.terminalId});

  @override
  State<AddDriverPage> createState() => _AddDriverPageState();
}

class _AddDriverPageState extends State<AddDriverPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _firstname = TextEditingController();
  final _middlename = TextEditingController();
  final _lastname = TextEditingController();
  final _birthdate = TextEditingController();
  final _address = TextEditingController();
  final _contactNumber = TextEditingController();
  final _email = TextEditingController();

  String? _gender;

  File? _licenseImage;
  File? _membershipIdImage;
  bool _submitting = false;

  List<Map<String, dynamic>> _vans = [];
  List<Map<String, dynamic>> _coops = [];
  int? _selectedVanId;
  int? _selectedCoopId;

  int _toInt(dynamic v) => v is int ? v : int.tryParse(v.toString()) ?? 0;

  @override
  void initState() {
    super.initState();
    _fetchVans();
    _fetchCoops();
  }

  Future<void> _fetchVans() async {
    try {
      final apiVans = await VanService.fetchVans(terminalId: widget.terminalId);
      final seen = <int>{};
      final filtered = apiVans.where((v) {
        final tid = _toInt(v['terminalId']);
        final id = _toInt(v['vanId']);
        final plate = (v['plateNum'] ?? '').toString().trim();
        final ok = tid == widget.terminalId && plate.isNotEmpty && id > 0 && !seen.contains(id);
        if (ok) seen.add(id);
        return ok;
      }).toList()
        ..sort((a, b) => (a['plateNum'] ?? '').toString().compareTo((b['plateNum'] ?? '').toString()));
      setState(() => _vans = filtered);
    } catch (e) {
      setState(() => _vans = []);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load vans: $e')));
      }
    }
  }

  Future<void> _fetchCoops() async {
    try {
      final list = await CooperativeService.getCooperativesByTerminal(widget.terminalId);
      setState(() => _coops = list);
    } catch (e) {
      setState(() => _coops = []);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load cooperatives: $e')));
      }
    }
  }

  Future<void> _pickImage(void Function(File) onPick) async {
    final x = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 75, maxWidth: 1600);
    if (x != null) onPick(File(x.path));
  }

  Widget _photoField(String label, File? file, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 4),
        Row(children: [
          const Expanded(child: SizedBox(height: 40)),
          IconButton(icon: const Icon(Icons.camera_alt, color: colorBlue), onPressed: onTap),
        ]),
        Container(
          height: 100,
          decoration: BoxDecoration(
            border: Border.all(color: colorBlue),
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey[200],
          ),
          child: file != null
              ? Image.file(file, fit: BoxFit.cover)
              : const Center(child: Icon(Icons.image, color: Colors.grey, size: 40)),
        ),
      ]),
    );
  }

  /// ✅ Opens a calendar for selecting birthdate
  Future<void> _selectBirthdate() async {
    final now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 25), // Default 25 years old
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year - 10), // Minimum age 10
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: colorBlue,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final formatted = DateFormat('yyyy-MM-dd').format(picked);
      setState(() => _birthdate.text = formatted);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_gender == null) return _snack('Please select gender');
    if (_vans.isEmpty) return _snack('No vans available for this terminal');
    if (_selectedVanId == null) return _snack('Please select a van');
    if (_selectedCoopId == null) return _snack('Please select a cooperative');
    if (_licenseImage == null) return _snack('Please capture the License image');
    if (_membershipIdImage == null) return _snack('Please capture the Membership ID image');

    setState(() => _submitting = true);
    try {
      final ok = await DriverService.addDriverWithFiles(
        fields: {
          'username': _username.text.trim(),
          'password': _password.text,
          'firstname': _firstname.text.trim(),
          'middlename': _middlename.text.trim(),
          'lastname': _lastname.text.trim(),
          'gender': _gender!,
          'birthdate': _birthdate.text.trim(),
          'address': _address.text.trim(),
          'contactNumber': _contactNumber.text.trim(),
          'email': _email.text.trim(),
          'vanId': _selectedVanId!.toString(),
          'cooperativeId': _selectedCoopId!.toString(),
          'terminalId': widget.terminalId.toString(),
          'status': 'active',
        },
        files: {
          'licenseNumber': _licenseImage!,
          'membershipIdNumber': _membershipIdImage!,
        },
      );
      if (!mounted) return;
      if (ok) {
        Navigator.pop(context, true);
      } else {
        _snack('Failed to add driver');
      }
    } catch (e) {
      if (mounted) _snack('Failed to add driver: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final noVans = _vans.isEmpty;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, colors: [colorEmerald, colorBlue, colorLightBlue]),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text('Add Driver', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 28)),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
                  ),
                  child: Form(
                    key: _formKey,
                    child: ListView(children: [
                      TextFormField(
                        controller: _username,
                        decoration: const InputDecoration(labelText: 'Username'),
                        validator: (v) => (v == null || v.isEmpty) ? 'Please enter a username' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _password,
                        decoration: const InputDecoration(labelText: 'Password'),
                        obscureText: true,
                        validator: (v) => (v == null || v.isEmpty) ? 'Please enter a password' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _firstname,
                        decoration: const InputDecoration(labelText: 'First Name'),
                        validator: (v) => (v == null || v.isEmpty) ? 'Please enter a first name' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(controller: _middlename, decoration: const InputDecoration(labelText: 'Middle Name')),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _lastname,
                        decoration: const InputDecoration(labelText: 'Last Name'),
                        validator: (v) => (v == null || v.isEmpty) ? 'Please enter a last name' : null,
                      ),
                      const SizedBox(height: 16),

                      // Gender
                      const Text('Gender', style: TextStyle(fontWeight: FontWeight.bold)),
                      RadioListTile<String>(
                        title: const Text('Male'),
                        value: 'Male',
                        groupValue: _gender,
                        onChanged: (v) => setState(() => _gender = v),
                      ),
                      RadioListTile<String>(
                        title: const Text('Female'),
                        value: 'Female',
                        groupValue: _gender,
                        onChanged: (v) => setState(() => _gender = v),
                      ),
                      const SizedBox(height: 16),

                      // ✅ Birthdate calendar
                      TextFormField(
                        controller: _birthdate,
                        readOnly: true,
                        onTap: _selectBirthdate,
                        decoration: const InputDecoration(
                          labelText: 'Birthdate',
                          hintText: 'Select birthdate',
                          suffixIcon: Icon(Icons.calendar_today, color: colorBlue),
                        ),
                        validator: (v) => v!.isEmpty ? 'Please select a birthdate' : null,
                      ),

                      const SizedBox(height: 16),
                      TextFormField(controller: _address, decoration: const InputDecoration(labelText: 'Address')),
                      const SizedBox(height: 16),
                      TextFormField(controller: _contactNumber, decoration: const InputDecoration(labelText: 'Contact Number')),
                      const SizedBox(height: 16),
                      TextFormField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
                      const SizedBox(height: 16),

                      _photoField('License (Photo)', _licenseImage, () => _pickImage((f) => setState(() => _licenseImage = f))),
                      _photoField('Membership ID (Photo)', _membershipIdImage, () => _pickImage((f) => setState(() => _membershipIdImage = f))),

                      DropdownButtonFormField<int>(
                        value: _selectedVanId,
                        items: _vans.map<DropdownMenuItem<int>>((v) {
                          return DropdownMenuItem<int>(
                            value: _toInt(v['vanId']),
                            child: Text((v['plateNum'] ?? '').toString()),
                          );
                        }).toList(),
                        onChanged: noVans ? null : (val) => setState(() => _selectedVanId = val),
                        decoration: const InputDecoration(labelText: 'Van (this terminal)'),
                        validator: (_) => noVans ? 'No vans available for this terminal' : (_selectedVanId == null ? 'Please select a van' : null),
                      ),
                      const SizedBox(height: 16),

                      DropdownButtonFormField<int>(
                        value: _selectedCoopId,
                        items: _coops.map<DropdownMenuItem<int>>((c) {
                          final id = _toInt(c['cooperativeId']);
                          final name = (c['name'] ?? c['cooperativeName'] ?? '').toString();
                          return DropdownMenuItem<int>(value: id, child: Text(name));
                        }).toList(),
                        onChanged: (v) => setState(() => _selectedCoopId = v),
                        decoration: const InputDecoration(labelText: 'Cooperative'),
                        validator: (v) => v == null ? 'Please select a cooperative' : null,
                      ),

                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: _submitting ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorBlue,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: _submitting
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text('Add Driver', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
