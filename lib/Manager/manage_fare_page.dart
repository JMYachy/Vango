import 'package:flutter/material.dart';
import 'package:vango2/service/fare_service.dart';
import 'edit_fare_page.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ManageFarePage extends StatefulWidget {
  final int terminalId;
  final String terminalName;

  const ManageFarePage({
    super.key,
    required this.terminalId,
    required this.terminalName,
  });

  @override
  State<ManageFarePage> createState() => _ManageFarePageState();
}

class _ManageFarePageState extends State<ManageFarePage> {
  List<Map<String, dynamic>> _fares = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetchFares();
  }

  Future<void> _fetchFares() async {
    setState(() => _loading = true);
    try {
      // ✅ ask server to filter by terminalId
      final fares = await FareService.getFares(terminalId: widget.terminalId);
      setState(() => _fares = fares);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Failed to load fares: $e")),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addFare() async {
    final destinationController = TextEditingController();
    final fareController = TextEditingController();
    String? selectedCategory;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setLocalState) {
            return AlertDialog(
              title: const Text('Add Fare'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: destinationController,
                    decoration: const InputDecoration(labelText: 'Destination'),
                  ),
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    items: const ['Student', 'PWD', 'Regular']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setLocalState(() => selectedCategory = v),
                    decoration: const InputDecoration(labelText: 'Category'),
                  ),
                  TextField(
                    controller: fareController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Fare'),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                TextButton(
                  child: const Text('Add'),
                  onPressed: () async {
                    final destination = destinationController.text.trim();
                    final parsedFare = double.tryParse(fareController.text.trim());

                    if (destination.isEmpty || selectedCategory == null || parsedFare == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please fill all fields correctly.')),
                      );
                      return;
                    }

                    try {
                      final ok = await FareService.addFare(
                        terminalId: widget.terminalId, // ✅ required
                        destination: destination,
                        category: selectedCategory!,
                        fare: parsedFare,
                      );
                      if (!mounted) return;
                      Navigator.pop(context);
                      if (ok) {
                        _fetchFares();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('❌ Server did not accept the fare.')),
                        );
                      }
                    } catch (e) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('❌ Failed to add fare: $e')),
                      );
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _editFare(Map<String, dynamic> fare) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditFarePage(fare: fare, onSave: _fetchFares),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, colors: [colorEmerald, colorBlue, colorLightBlue]),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'Manage Fares\nfor ${widget.terminalName}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 28),
                  ),
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
                    ),
                    child: _loading
                        ? const Center(child: CircularProgressIndicator(color: colorBlue))
                        : _fares.isEmpty
                        ? const Center(child: Text('No fares found.', style: TextStyle(color: colorBlue)))
                        : ListView.separated(
                      itemCount: _fares.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final fare = _fares[index];
                        return ListTile(
                          title: Text(
                            'Destination: ${fare['destination']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('Category: ${fare['category']}\nFare: ${fare['fare']}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit, color: colorBlue),
                            onPressed: () => _editFare(fare),
                          ),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
        onPressed: _addFare,
        backgroundColor: colorBlue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
