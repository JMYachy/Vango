import 'package:flutter/material.dart';
import 'package:vango2/service/dispatcher_service.dart' show DispatcherService;

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class DispatcherManagementPage extends StatefulWidget {
  final int terminalId;
  final String? terminalName; // optional, if already passed from login

  const DispatcherManagementPage({
    super.key,
    required this.terminalId,
    this.terminalName,
  });

  @override
  State<DispatcherManagementPage> createState() =>
      _DispatcherManagementPageState();
}

class _DispatcherManagementPageState extends State<DispatcherManagementPage> {
  List<Map<String, dynamic>> _dispatchers = [];
  bool _isLoading = true;
  String? _terminalName;

  @override
  void initState() {
    super.initState();
    _terminalName = widget.terminalName; // ✅ prefer name from login if available
    _fetchDispatchers();
  }

  Future<void> _fetchDispatchers() async {
    setState(() => _isLoading = true);

    try {
      print("➡️ Fetching dispatchers for terminalId=${widget.terminalId}");
      final dispatchers =
      await DispatcherService.getDispatchersByTerminal(widget.terminalId);

      setState(() {
        _dispatchers = dispatchers;
        if (_dispatchers.isNotEmpty) {
          _terminalName = _dispatchers[0]['terminalName']; // ✅ use API value
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching dispatchers: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleStatus(
      Map<String, dynamic> dispatcher, bool newValue) async {
    final int id = int.tryParse(dispatcher['dispatcherId'].toString()) ?? 0;
    if (id == 0) return;

    final oldStatus = dispatcher['status'];
    final newStatus = newValue ? "Active" : "Inactive";

    setState(() {
      dispatcher['status'] = newStatus;
    });

    try {
      final response = await DispatcherService.updateDispatcherStatus(
        dispatcherId: id,
        status: newStatus,
      );
      if (response['success'] != true) {
        throw Exception("Failed to update on server");
      }
    } catch (e) {
      if (mounted) {
        setState(() => dispatcher['status'] = oldStatus);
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
            padding:
            const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'Manage Dispatchers\nfor ${_terminalName ?? "Unknown Terminal"}',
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
                      color: Colors.white.withValues(alpha: 0.95),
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
                        : _dispatchers.isEmpty
                        ? const Center(
                      child: Text(
                        'No dispatchers found.',
                        style: TextStyle(color: colorBlue),
                      ),
                    )
                        : ListView.separated(
                      itemCount: _dispatchers.length,
                      separatorBuilder: (context, index) =>
                      const Divider(),
                      itemBuilder: (context, index) {
                        final d = _dispatchers[index];
                        final fname = (d['firstname'] ?? '').toString();
                        final lname = (d['lastname'] ?? '').toString();
                        final uname = (d['username'] ?? '').toString();
                        final status =
                        (d['status'] ?? 'Inactive').toString();
                        final active =
                            status.toLowerCase() == 'active';

                        return ListTile(
                          title: Text(
                            '$fname $lname',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Username: $uname\n'
                                'Terminal: ${d['terminalName'] ?? _terminalName ?? "Unknown"}\n'
                                'Status: $status',
                          ),
                          trailing: Switch(
                            value: active,
                            activeColor: colorBlue,
                            onChanged: (val) =>
                                _toggleStatus(d, val),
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
    );
  }
}
