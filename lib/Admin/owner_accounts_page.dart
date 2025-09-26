import 'package:flutter/material.dart';
import 'package:vango2/service/owner_service.dart' show OwnerService;

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class OwnerAccountsPage extends StatefulWidget {
  const OwnerAccountsPage({super.key});

  @override
  State<OwnerAccountsPage> createState() => _OwnerAccountsPageState();
}

class _OwnerAccountsPageState extends State<OwnerAccountsPage> {
  List<Map<String, dynamic>> _owners = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchOwners();
  }

  Future<void> _fetchOwners() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final owners = await OwnerService.getOwners();
      setState(() {
        _owners = owners;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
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
                    'Owner Accounts',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))
                      ],
                    ),
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _error != null
                        ? _ErrorView(message: _error!, onRetry: _fetchOwners)
                        : _owners.isEmpty
                        ? const Center(
                      child: Text(
                        'No owners found.',
                        style: TextStyle(color: colorBlue),
                      ),
                    )
                        : RefreshIndicator(
                      onRefresh: _fetchOwners,
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: _owners.length,
                        separatorBuilder: (context, index) => const Divider(),
                        itemBuilder: (context, index) {
                          final o = _owners[index];
                          return ListTile(
                            leading: const Icon(Icons.person, color: colorBlue),
                            title: Text(
                              (o['username'] ?? '').toString(),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              'Name: ${(o['firstname'] ?? '').toString()} '
                                  '${(o['middlename'] ?? '').toString()} '
                                  '${(o['lastname'] ?? '').toString()}\n'
                                  'Gender: ${(o['gender'] ?? 'N/A').toString()}\n'
                                  'Birthdate: ${(o['birthdate'] ?? 'N/A').toString()}\n'
                                  'Address: ${(o['address'] ?? 'N/A').toString()}\n'
                                  'Contact: ${(o['contactNumber'] ?? 'N/A').toString()}\n'
                                  'Email: ${(o['email'] ?? 'N/A').toString()}\n'
                                  'Permit Date: ${(o['dateOfBusinessPermitRegistration'] ?? 'N/A').toString()}\n'
                                  'Terminal: ${(o['terminal'] ?? 'N/A').toString()}\n'
                                  'Status: ${(o['status'] ?? 'Inactive').toString()}',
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 40),
            const SizedBox(height: 8),
            Text(message,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorBlue,
                foregroundColor: Colors.white,
              ),
            )
          ],
        ),
      ),
    );
  }
}
