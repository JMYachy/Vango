import 'package:flutter/material.dart';
import 'package:vango2/service/membership_service.dart' show MembershipService;


const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class MembershipRequestsPage extends StatefulWidget {
  final String managerUsername;

  const MembershipRequestsPage({
    super.key,
    required this.managerUsername,
  });

  @override
  State<MembershipRequestsPage> createState() => _MembershipRequestsPageState();
}

class _MembershipRequestsPageState extends State<MembershipRequestsPage> {
  List<Map<String, dynamic>> _requests = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    setState(() => _loading = true);
    try {
      final requests = await MembershipService.getMembershipRequests();
      setState(() {
        _requests = requests;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading requests: $e")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _handleRequest(int requestId, bool isApproved) async {
    try {
      final success = await MembershipService.handleMembershipRequest(
        requestId: requestId,
        isApproved: isApproved,
      );

      if (success) {
        _fetchRequests(); // refresh list after approval/denial
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to process request")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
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
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'Membership Requests\n- ${widget.managerUsername}',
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
                    child: _loading
                        ? const Center(child: CircularProgressIndicator())
                        : _requests.isEmpty
                        ? const Center(
                      child: Text(
                        'No membership requests found.',
                        style: TextStyle(color: colorBlue),
                      ),
                    )
                        : ListView.separated(
                      itemCount: _requests.length,
                      separatorBuilder: (context, index) =>
                      const Divider(),
                      itemBuilder: (context, index) {
                        final request = _requests[index];
                        return ListTile(
                          title: Text(
                            request['username'] ?? '',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Terminal: ${request['terminalName'] ?? 'N/A'}\n'
                                'Cooperative: ${request['cooperative'] ?? 'N/A'}\n'
                                'Plate: ${request['plateNumber'] ?? 'N/A'}\n'
                                'Status: ${request['status']}',
                          ),
                          trailing: request['status'] == 'pending'
                              ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.check,
                                    color: Colors.green),
                                onPressed: () => _handleRequest(
                                    request['id'], true),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close,
                                    color: Colors.red),
                                onPressed: () => _handleRequest(
                                    request['id'], false),
                              ),
                            ],
                          )
                              : Text(
                            request['status'] == 'approved'
                                ? 'Approved'
                                : 'Denied',
                            style: TextStyle(
                              color: request['status'] ==
                                  'approved'
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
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
