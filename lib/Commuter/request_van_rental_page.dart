import 'package:flutter/material.dart';
import 'package:vango2/service/rental_service.dart' show RentalService;
import 'add_edit_rental_page.dart';
import 'contact_driver_page.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class RequestVanRentalPage extends StatefulWidget {
  final int commuterId;
  const RequestVanRentalPage({super.key, required this.commuterId});

  @override
  State<RequestVanRentalPage> createState() => _RequestVanRentalPageState();
}

class _RequestVanRentalPageState extends State<RequestVanRentalPage> {
  List<Map<String, dynamic>> rentals = [];

  @override
  void initState() {
    super.initState();
    _loadRentals();
  }

  Future<void> _loadRentals() async {
    try {
      final result = await RentalService.getRentalsByCommuter(widget.commuterId);
      setState(() {
        rentals = result;
      });
    } catch (e) {
      print("Error loading rentals: $e");
    }
  }


  Future<void> _navigateToAddRental() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditRentalPage(
          commuterId: widget.commuterId,
          onSave: _loadRentals,
        ),
      ),
    );
    _loadRentals();
  }

  void _navigateToContactDriver() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ContactDriverPage(),
      ),
    );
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
                const Padding(
                  padding: EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'My Rental Requests',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _navigateToAddRental,
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: const Text(
                      'Add Rental Request',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _navigateToContactDriver,
                    icon: const Icon(Icons.contact_phone, color: Colors.white),
                    label: const Text(
                      'Contact Driver',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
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
                    child: rentals.isEmpty
                        ? const Center(
                      child: Text(
                        'No rental requests found.',
                        style: TextStyle(fontSize: 18, color: colorBlue),
                      ),
                    )
                        : ListView.separated(
                      itemCount: rentals.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final rental = rentals[index];
                        return ListTile(
                          leading: const Icon(Icons.directions_bus, color: colorBlue),
                          title: Text(
                            rental['destination'] ?? '',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('Status: ${rental['status'] ?? ''}'),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Date Needed:', style: TextStyle(fontSize: 12)),
                              Text(
                                rental['dateNeed'] ?? '',
                                style: const TextStyle(fontSize: 14, color: colorEmerald),
                              ),
                            ],
                          ),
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