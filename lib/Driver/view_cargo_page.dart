import 'package:flutter/material.dart';
import 'package:vango2/service/cargo_service.dart' show CargoService;


// Color palette (reuse from main_dashboard.dart)
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ViewCargoPage extends StatefulWidget {
  final String driverFullName;

  const ViewCargoPage({super.key, required this.driverFullName});

  @override
  State<ViewCargoPage> createState() => _ViewCargoPageState();
}

class _ViewCargoPageState extends State<ViewCargoPage> {
  List<Map<String, dynamic>> _cargoList = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchCargoData();
  }

  Future<void> _fetchCargoData() async {
    try {
      final results = await CargoService.getCargoByDriver(widget.driverFullName);
      setState(() {
        _cargoList = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            colors: [
              colorEmerald,
              colorBlue,
              colorLightBlue,
            ],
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
                    'View Cargo\n${widget.driverFullName}',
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
                        : _errorMessage != null
                        ? Center(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    )
                        : _cargoList.isEmpty
                        ? const Center(
                      child: Text(
                        'No cargo records found.',
                        style: TextStyle(color: colorBlue),
                      ),
                    )
                        : ListView.separated(
                      itemCount: _cargoList.length,
                      separatorBuilder: (context, index) =>
                      const Divider(),
                      itemBuilder: (context, index) {
                        final cargo = _cargoList[index];
                        return ListTile(
                          title: Text(
                            'Item: ${cargo['item']}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text('Quantity: ${cargo['quantity']}'),
                              Text('Date: ${cargo['date']}'),
                              Text('Sender: ${cargo['sender']}'),
                              Text('Receiver: ${cargo['receiver']}'),
                              Text('Terminal: ${cargo['terminalName']}'),
                              Text('Driver: ${cargo['driverName']}'),
                              Text('Van Plate Number: ${cargo['plateNum']}'),
                            ],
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
