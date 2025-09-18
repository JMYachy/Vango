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
  TerminalRequestsService(baseUrl: "http://10.0.2.2/api"); // add :8080 if needed

  List<Map<String, dynamic>> _requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    setState(() => _isLoading = true);
    try {
      final requests = await _service.getPendingRequests();
      setState(() => _requests = requests);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading requests: $e")),
      );
    }
    setState(() => _isLoading = false);
  }

  Future<void> _handleRequest(int requestId, bool isAccepted) async {
    try {
      await _service.handleRequest(requestId, isAccepted);
      _fetchRequests();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error updating request: $e")),
      );
    }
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
                const Padding(
                  padding: EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'Terminal Requests',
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
                        BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
                      ],
                    ),
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _requests.isEmpty
                        ? const Center(
                        child: Text('No pending requests.', style: TextStyle(color: colorBlue)))
                        : ListView.separated(
                      itemCount: _requests.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final request = _requests[index];
                        final String? fileName = request['businessPermit'] as String?;
                        final String imgUrl = _permitUrl(fileName);

                        final subtitleWidgets = <Widget>[
                          Text(
                            'Manager: ${request['username'] ?? ''}\n'
                                'Address: ${request['address'] ?? ''}\n'
                                'Business Permit: ${fileName ?? ''}',
                          ),
                        ];

                        if (imgUrl.isNotEmpty) {
                          subtitleWidgets.add(const SizedBox(height: 8));
                          subtitleWidgets.add(
                            GestureDetector(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ImageViewerPage(
                                      imageUrl: imgUrl,
                                      heroTag: fileName!, // safe because imgUrl not empty
                                      title: 'Business Permit',
                                    ),
                                  ),
                                );
                              },
                              child: Hero(
                                tag: fileName!,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    imgUrl,
                                    height: 90,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    loadingBuilder: (c, w, p) {
                                      if (p == null) return w;
                                      return Container(
                                        height: 90,
                                        alignment: Alignment.center,
                                        child: const SizedBox(
                                            height: 22, width: 22, child: CircularProgressIndicator()),
                                      );
                                    },
                                    errorBuilder: (c, e, s) => Container(
                                      height: 90,
                                      alignment: Alignment.center,
                                      color: Colors.black12,
                                      child: const Text('Image unavailable',
                                          style: TextStyle(color: Colors.black54)),
                                    ),
                                  ),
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
                          trailing: (request['status']?.toLowerCase() == 'pending')
                              ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.check, color: Colors.green),
                                onPressed: () => _handleRequest(request['id'], true),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, color: Colors.red),
                                onPressed: () => _handleRequest(request['id'], false),
                              ),
                            ],
                          )
                              : Text(
                            (request['status'] == 'accepted') ? 'Accepted' : 'Denied',
                            style: TextStyle(
                              color: (request['status'] == 'accepted') ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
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
    );
  }
}

/// Full-screen, zoomable image viewer with Hero transition.
class ImageViewerPage extends StatelessWidget {
  final String imageUrl;
  final String heroTag;
  final String title;

  const ImageViewerPage({
    super.key,
    required this.imageUrl,
    required this.heroTag,
    this.title = 'Image',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(title),
      ),
      body: Center(
        child: Hero(
          tag: heroTag,
          child: InteractiveViewer(
            minScale: 0.5,
            maxScale: 4.0,
            child: Image.network(
              imageUrl,
              fit: BoxFit.contain,
              loadingBuilder: (c, w, p) {
                if (p == null) return w;
                return const SizedBox(
                  height: 48, width: 48,
                  child: CircularProgressIndicator(color: Colors.white),
                );
              },
              errorBuilder: (c, e, s) => const Text('Failed to load image', style: TextStyle(color: Colors.white70)),
            ),
          ),
        ),
      ),
    );
  }
}
