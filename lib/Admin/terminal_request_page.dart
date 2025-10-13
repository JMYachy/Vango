import 'package:flutter/material.dart';
import 'package:vango2/service/terminal_requests_service.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class TerminalRequestsPage extends StatefulWidget {
  const TerminalRequestsPage({super.key});

  @override
  State<TerminalRequestsPage> createState() => _TerminalRequestsPageState();
}

class _TerminalRequestsPageState extends State<TerminalRequestsPage> {
  final TerminalRequestsService _service =
  TerminalRequestsService(baseUrl: "https://vangoph.com/api");

  List<Map<String, dynamic>> _requests = [];
  bool _isLoading = true;
  String _filter = 'pending'; // pending | accepted | denied

  final Map<String, String> _filterLabels = {
    'pending': 'Pending',
    'accepted': 'Accepted',
    'denied': 'Rejected',
  };

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    setState(() => _isLoading = true);
    try {
      final requests = await _service.getRequestsByStatus(_filter);
      setState(() => _requests = requests);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading requests: $e")),
      );
    }
    setState(() => _isLoading = false);
  }

  Future<void> _handleRequest(int requestId, bool isAccepted) async {
    if (!isAccepted) {
      final reason = await _showRejectionDialog();
      if (reason == null || reason.trim().isEmpty) return;
      await _service.handleRequest(requestId, isAccepted, reason: reason);
    } else {
      await _service.handleRequest(requestId, isAccepted);
    }
    _fetchRequests();
  }

  Future<String?> _showRejectionDialog() async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Reason for Rejection"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: "Enter reason...",
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text("Submit"),
          ),
        ],
      ),
    );
  }

  String _permitUrl(String? filename) {
    if (filename == null || filename.isEmpty) return '';
    final base = _service.baseUrl.endsWith('/')
        ? _service.baseUrl.substring(0, _service.baseUrl.length - 1)
        : _service.baseUrl;
    return "$base/uploads/$filename";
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
                const Text(
                  'Terminal Requests',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 28,
                  ),
                ),
                const SizedBox(height: 16),

                // 🔽 Dropdown Filter
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _filter,
                      icon: const Icon(Icons.arrow_drop_down, color: colorBlue),
                      dropdownColor: Colors.white,
                      style: const TextStyle(
                        color: colorBlue,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      items: _filterLabels.entries
                          .map((entry) => DropdownMenuItem<String>(
                        value: entry.key,
                        child: Text(entry.value),
                      ))
                          .toList(),
                      onChanged: (newValue) {
                        if (newValue != null && _filter != newValue) {
                          setState(() => _filter = newValue);
                          _fetchRequests();
                        }
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
                      ],
                    ),
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _requests.isEmpty
                        ? const Center(
                      child: Text(
                        'No requests found.',
                        style: TextStyle(color: colorBlue),
                      ),
                    )
                        : ListView.separated(
                      itemCount: _requests.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final request = _requests[index];
                        final String? fileName = request['businessPermit'] as String?;
                        final String imgUrl = _permitUrl(fileName);

                        final subtitleWidgets = <Widget>[
                          Text(
                            'Owner: ${request['firstname'] ?? ''} '
                                '${request['middlename'] ?? ''} '
                                '${request['lastname'] ?? ''}\n'
                                'Username: ${request['username'] ?? ''}\n'
                                'Gender: ${request['gender'] ?? ''}\n'
                                'Birthdate: ${request['birthdate'] ?? ''}\n'
                                'Contact: ${request['contactNumber'] ?? ''}\n'
                                'Email: ${request['email'] ?? ''}\n'
                                'Address: ${request['ownerAddress'] ?? ''}\n'
                                'Business Permit: ${fileName ?? ''}',
                          ),
                        ];

                        if (_filter == 'denied' &&
                            (request['rejectionReason'] != null &&
                                request['rejectionReason'].toString().isNotEmpty)) {
                          subtitleWidgets.add(const SizedBox(height: 6));
                          subtitleWidgets.add(
                            Text(
                              "❌ Reason: ${request['rejectionReason']}",
                              style: const TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }

                        if (imgUrl.isNotEmpty) {
                          subtitleWidgets.add(const SizedBox(height: 8));
                          subtitleWidgets.add(
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                imgUrl,
                                height: 100,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (c, e, s) => Container(
                                  height: 100,
                                  color: Colors.black12,
                                  alignment: Alignment.center,
                                  child: const Text("Permit unavailable"),
                                ),
                              ),
                            ),
                          );
                        }

                        return ListTile(
                          leading: const Icon(Icons.location_on, color: colorBlue),
                          title: Text(
                            request['terminalName'] ?? '',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: subtitleWidgets,
                          ),
                          trailing: (_filter == 'pending')
                              ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.check, color: Colors.green),
                                onPressed: () =>
                                    _handleRequest(request['id'], true),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, color: Colors.red),
                                onPressed: () =>
                                    _handleRequest(request['id'], false),
                              ),
                            ],
                          )
                              : Text(
                            _filter == 'accepted'
                                ? '✅ Accepted'
                                : '❌ Rejected',
                            style: TextStyle(
                              color: _filter == 'accepted'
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
