import 'package:flutter/material.dart';
import '../service/van_service.dart';
import 'add_van_page.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class VanManagementPage extends StatefulWidget {
  final int terminalId;
  final String terminalName;

  const VanManagementPage({
    super.key,
    required this.terminalId,
    required this.terminalName,
  });

  @override
  State<VanManagementPage> createState() => _VanManagementPageState();
}

class _VanManagementPageState extends State<VanManagementPage> {
  List<Map<String, dynamic>> _vans = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchVans();
  }

  Future<void> _fetchVans() async {
    setState(() => _loading = true);
    try {
      final vans = await VanService.fetchVans(terminalId: widget.terminalId);
      if (!mounted) return;
      setState(() => _vans = vans);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching vans: $e")),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addVan() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddVanPage(
          terminalId: widget.terminalId,
          terminalName: widget.terminalName,
        ),
      ),
    );
    _fetchVans();
  }

  Future<void> _toggleStatus(int index, bool active) async {
    final van = _vans[index];
    final id = int.tryParse(van['vanId']?.toString() ?? '') ?? 0;
    if (id == 0) return;

    final prev = van['status']?.toString() ?? 'Active';
    setState(() => _vans[index]['status'] = active ? 'Active' : 'Inactive');

    try {
      final ok = await VanService.setVanStatus(vanId: id, active: active);
      if (!ok) throw Exception("Server returned failure");
    } catch (e) {
      if (!mounted) return;
      setState(() => _vans[index]['status'] = prev);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update status: $e")),
      );
    }
  }

  Widget _infoLine(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 2),
    child: RichText(
      text: TextSpan(
        style: const TextStyle(color: Colors.black87, fontSize: 13.5),
        children: [
          TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w600)),
          TextSpan(text: value),
        ],
      ),
    ),
  );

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
                    'Manage Vans',
                    style: TextStyle(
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
                            offset: Offset(0, 4)),
                      ],
                    ),
                    child: _loading
                        ? const Center(
                        child:
                        CircularProgressIndicator(color: colorBlue))
                        : _vans.isEmpty
                        ? const Center(
                        child: Text('No vans found.',
                            style: TextStyle(color: colorBlue)))
                        : RefreshIndicator(
                      onRefresh: _fetchVans,
                      child: ListView.separated(
                        itemCount: _vans.length,
                        separatorBuilder: (_, __) =>
                        const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final v = _vans[index];
                          final plate =
                          (v['plateNum'] ?? '').toString();
                          final coop =
                          (v['cooperative'] ?? '').toString();
                          final qty =
                          (v['quantity'] ?? '').toString();
                          final terminal =
                          (v['terminalName'] ?? '').toString();
                          final status =
                          (v['status'] ?? 'Active').toString();
                          final active =
                              status.toLowerCase() == 'active';

                          return Card(
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(12)),
                            elevation: 0,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Chip(
                                        label: Text(plate.isEmpty
                                            ? 'No Plate'
                                            : plate),
                                        visualDensity:
                                        VisualDensity.compact,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          coop.isEmpty ? '—' : coop,
                                          style: const TextStyle(
                                            fontWeight:
                                            FontWeight.w700,
                                            fontSize: 16,
                                          ),
                                          overflow:
                                          TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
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
                                              FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Switch(
                                            value: active,
                                            activeColor: colorBlue,
                                            onChanged: (val) =>
                                                _toggleStatus(
                                                    index, val),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  _infoLine('Quantity', qty),
                                  _infoLine('Terminal', terminal),
                                  _infoLine('Status', status),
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
        onPressed: _addVan,
        backgroundColor: colorBlue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
