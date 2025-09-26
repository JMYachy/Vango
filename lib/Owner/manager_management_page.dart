import 'package:flutter/material.dart';
import 'package:vango2/service/manager_service.dart' show ManagerService;
import 'add_manager_page.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ManagerManagementPage extends StatefulWidget {
  final int terminalId;
  final String? terminalName;

  const ManagerManagementPage({
    super.key,
    required this.terminalId,
    this.terminalName,
  });

  @override
  State<ManagerManagementPage> createState() => _ManagerManagementPageState();
}

class _ManagerManagementPageState extends State<ManagerManagementPage> {
  List<Map<String, dynamic>> _managers = [];
  bool _isLoading = true;
  String? _terminalName;

  @override
  void initState() {
    super.initState();
    _terminalName = widget.terminalName;
    _fetchManagers();
  }

  Future<void> _fetchManagers() async {
    setState(() => _isLoading = true);

    try {
      final managers = await ManagerService.getManagersByTerminal(widget.terminalId);

      setState(() {
        _managers = managers;
        if (_managers.isNotEmpty) {
          _terminalName = _managers[0]['terminalName'];
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching managers: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleStatus(Map<String, dynamic> manager, bool newValue) async {
    final int id = int.tryParse(manager['managerId'].toString()) ?? 0;
    if (id == 0) return;

    final oldStatus = manager['status'];
    final newStatus = newValue ? "Active" : "Inactive";

    setState(() {
      manager['status'] = newStatus;
    });

    try {
      final response = await ManagerService.updateManagerStatus(
        managerId: id,
        status: newStatus,
      );
      if (response['success'] != true) {
        throw Exception("Failed to update on server");
      }
    } catch (e) {
      if (mounted) {
        setState(() => manager['status'] = oldStatus);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating status: $e')),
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
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'Manage Managers\nfor ${_terminalName ?? "Unknown Terminal"}',
                    textAlign: TextAlign.center,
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
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _managers.isEmpty
                        ? const Center(
                      child: Text(
                        'No managers found.',
                        style: TextStyle(color: colorBlue),
                      ),
                    )
                        : ListView.separated(
                      itemCount: _managers.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final m = _managers[index];
                        final fullname =
                        '${m['firstname'] ?? ''} ${m['middlename'] ?? ''} ${m['lastname'] ?? ''}'.trim();
                        final uname = (m['username'] ?? '').toString();
                        final gender = (m['gender'] ?? 'N/A').toString();
                        final birthdate = (m['birthdate'] ?? 'N/A').toString();
                        final email = (m['email'] ?? 'N/A').toString();
                        final contact = (m['contactNumber'] ?? 'N/A').toString();
                        final status = (m['status'] ?? 'Inactive').toString();
                        final active = status.toLowerCase() == 'active';

                        return ListTile(
                          title: Text(
                            fullname,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Username: $uname\n'
                                'Gender: $gender\n'
                                'Birthdate: $birthdate\n'
                                'Email: $email\n'
                                'Contact: $contact\n'
                                'Terminal: ${m['terminalName'] ?? _terminalName ?? "Unknown"}\n'
                                'Status: $status',
                          ),
                          trailing: Switch(
                            value: active,
                            activeColor: colorBlue,
                            onChanged: (val) => _toggleStatus(m, val),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          tileColor: Colors.white,
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: colorBlue,
        child: const Icon(Icons.person_add, color: Colors.white),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddManagerPage(terminalId: widget.terminalId),
            ),
          );
          if (result == true) {
            _fetchManagers();
          }
        },
        tooltip: 'Add Manager',
      ),
    );
  }
}
