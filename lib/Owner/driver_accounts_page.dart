import 'package:flutter/material.dart';
import 'package:vango2/service/driver_service.dart';
import 'add_driver_page.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class DriverAccountsPage extends StatefulWidget {
  final int terminalId;
  const DriverAccountsPage({super.key, required this.terminalId});

  @override
  State<DriverAccountsPage> createState() => _DriverAccountsPageState();
}

class _DriverAccountsPageState extends State<DriverAccountsPage> {
  List<Map<String, dynamic>> _drivers = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetchDrivers();
  }

  Future<void> _fetchDrivers() async {
    setState(() => _loading = true);
    try {
      final list = await DriverService.getDrivers(terminalId: widget.terminalId);
      setState(() => _drivers = list);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error fetching drivers: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool _isImagePath(String? s) {
    if (s == null) return false;
    final p = s.toLowerCase();
    return p.contains('uploads/') ||
        p.endsWith('.jpg') ||
        p.endsWith('.jpeg') ||
        p.endsWith('.png') ||
        p.endsWith('.webp') ||
        p.endsWith('.gif');
  }

  Widget _thumb(String? path) {
    if (_isImagePath(path)) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.network(
          DriverService.fileUrl(path),
          width: 70,
          height: 70,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _thumbFallback(),
        ),
      );
    }
    return _thumbFallback();
  }

  Widget _thumbFallback() => Container(
    width: 70,
    height: 70,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Colors.grey[200],
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: Colors.black12),
    ),
    child: const Icon(Icons.image, color: Colors.grey),
  );

  Future<void> _toggleStatus(Map<String, dynamic> driver, bool value) async {
    final idx = _drivers.indexOf(driver);
    if (idx < 0) return;

    final prev = (_drivers[idx]['status'] ?? 'Active').toString();
    setState(() => _drivers[idx]['status'] = value ? 'Active' : 'Inactive');

    try {
      final id = int.tryParse(driver['driverId']?.toString() ?? '') ?? 0;
      if (id == 0) throw Exception('Missing driverId');
      final ok =
      await DriverService.setDriverStatus(driverId: id, active: value);
      if (!ok) throw Exception('Server rejected update');
    } catch (e) {
      if (!mounted) return;
      setState(() => _drivers[idx]['status'] = prev);
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update status: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              colors: [colorEmerald, colorBlue, colorLightBlue]),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: Text('Driver Accounts',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 28)),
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
                            offset: Offset(0, 4)),
                      ],
                    ),
                    child: _loading
                        ? const Center(child: CircularProgressIndicator())
                        : _drivers.isEmpty
                        ? const Center(
                        child: Text('No drivers found.',
                            style: TextStyle(color: colorBlue)))
                        : RefreshIndicator(
                      onRefresh: _fetchDrivers,
                      child: ListView.builder(
                        itemCount: _drivers.length,
                        itemBuilder: (context, i) {
                          final d = _drivers[i];
                          final first =
                          (d['firstname'] ?? '').toString();
                          final last =
                          (d['lastname'] ?? '').toString();
                          final username =
                          (d['username'] ?? '').toString();
                          final role =
                          (d['role'] ?? 'Driver').toString();
                          final plate =
                          (d['plateNum'] ?? d['van'] ?? '')
                              .toString();
                          final coop =
                          (d['cooperative'] ?? '').toString();
                          final status =
                          (d['status'] ?? 'Active').toString();
                          final active =
                              status.toLowerCase() == 'active';

                          final licensePath =
                          (d['licenseNumber'] ?? '').toString();
                          final memberPath =
                          (d['membershipIDNumber'] ?? '')
                              .toString();

                          return Card(
                            margin: const EdgeInsets.symmetric(
                                vertical: 6),
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(12)),
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  // Header row (name + switch)
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '$first $last',
                                          style: const TextStyle(
                                              fontWeight:
                                              FontWeight.bold,
                                              fontSize: 16),
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize:
                                        MainAxisSize.min,
                                        children: [
                                          Text(
                                            active
                                                ? 'Active'
                                                : 'Inactive',
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: active
                                                    ? Colors.green
                                                    : Colors.red,
                                                fontWeight:
                                                FontWeight.w600),
                                          ),
                                          const SizedBox(width: 6),
                                          Switch(
                                            value: active,
                                            activeColor: colorBlue,
                                            onChanged: (val) =>
                                                _toggleStatus(
                                                    d, val),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 8),

                                  // Images side by side
                                  Row(
                                    children: [
                                      _thumb(licensePath),
                                      const SizedBox(width: 8),
                                      _thumb(memberPath),
                                    ],
                                  ),

                                  const SizedBox(height: 8),

                                  // Info lines
                                  Text('Username: $username'),
                                  Text('Role: $role'),
                                  if (plate.isNotEmpty)
                                    Text('Van: $plate'),
                                  if (coop.isNotEmpty)
                                    Text('Cooperative: $coop'),
                                  Text('Status: $status'),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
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
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => AddDriverPage(terminalId: widget.terminalId)),
          );
          if (mounted) _fetchDrivers();
        },
      ),
    );
  }
}
