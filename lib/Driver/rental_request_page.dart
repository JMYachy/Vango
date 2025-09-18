import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:vango2/service/manage_rental_service.dart' show ManageRentalService;


const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

class RentalRequestPage extends StatefulWidget {
  const RentalRequestPage({super.key});

  @override
  State<RentalRequestPage> createState() => _RentalRequestPageState();
}

class _RentalRequestPageState extends State<RentalRequestPage> {
  List<Map<String, dynamic>> _rentalRequests = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initNotifications();
    _fetchPendingRentalRequests();
  }

  Future<void> _initNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings =
    InitializationSettings(android: initializationSettingsAndroid);
    await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  Future<void> _fetchPendingRentalRequests() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final results = await ManageRentalService.getPendingRentals();
      setState(() {
        _rentalRequests = results;
      });
    } catch (e) {
      debugPrint("Error fetching rentals: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _acceptRental(Map<String, dynamic> rental) async {
    final response =
    await ManageRentalService.acceptRental(rental['rentalId']);

    if (response['success'] == true) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Rental Request Accepted'),
          content: Text(response['message'] ??
              "The commuter has been notified successfully."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _fetchPendingRentalRequests();
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message'] ?? "Failed to accept rental"),
          backgroundColor: Colors.red,
        ),
      );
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
                const Padding(
                  padding: EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'Pending Rental Requests',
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
                        : _rentalRequests.isEmpty
                        ? const Center(
                      child: Text(
                        'No pending rental requests.',
                        style: TextStyle(color: colorBlue),
                      ),
                    )
                        : ListView.separated(
                      itemCount: _rentalRequests.length,
                      separatorBuilder: (context, index) =>
                      const Divider(),
                      itemBuilder: (context, index) {
                        final request = _rentalRequests[index];
                        return ListTile(
                          title: Text(
                            'Destination: ${request['destination']}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text('Date: ${request['date']}'),
                              Text(
                                  'Contact: ${request['customerContact']}'),
                              Text('Quantity: ${request['quantity']}'),
                              Text('Date Needed: ${request['dateNeed']}'),
                              Text('Days: ${request['days']}'),
                            ],
                          ),
                          trailing: ElevatedButton(
                            onPressed: () => _acceptRental(request),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorBlue,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Accept',
                              style: TextStyle(color: Colors.white),
                            ),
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
