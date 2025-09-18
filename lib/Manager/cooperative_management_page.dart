import 'package:flutter/material.dart';
import 'package:vango2/service/cooperative_service.dart' show CooperativeService;
import 'add_cooperative_page.dart';

// Color palette
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class CooperativeManagementPage extends StatefulWidget {
  const CooperativeManagementPage({super.key});

  @override
  State<CooperativeManagementPage> createState() => _CooperativeManagementPageState();
}

class _CooperativeManagementPageState extends State<CooperativeManagementPage> {
  List<Map<String, dynamic>> _cooperatives = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCooperatives();
  }

  Future<void> _fetchCooperatives() async {
    try {
      final result = await CooperativeService.getCooperatives();
      setState(() {
        _cooperatives = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print("Error fetching cooperatives: $e");
    }
  }

  Future<void> _addCooperative() async {
    final added = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddCooperativePage()),
    );

    if (added == true) {
      _fetchCooperatives();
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
                    'Manage Cooperatives',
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
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _cooperatives.isEmpty
                        ? const Center(
                      child: Text(
                        'No cooperatives found.',
                        style: TextStyle(color: colorBlue),
                      ),
                    )
                        : ListView.separated(
                      itemCount: _cooperatives.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final cooperative = _cooperatives[index];
                        return ListTile(
                          title: Text(
                            cooperative['name'],
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Address: ${cooperative['address']}',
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
        onPressed: _addCooperative,
        backgroundColor: colorBlue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
