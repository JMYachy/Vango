import 'package:flutter/material.dart';
import '../service/terminal_service.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class TerminalPage extends StatefulWidget {
  const TerminalPage({super.key});

  @override
  State<TerminalPage> createState() => _TerminalPageState();
}

class _TerminalPageState extends State<TerminalPage> {
  List<Map<String, dynamic>> _terminals = [];
  bool _isLoading = true;
  String? _errorMessage;

  static const String _uploadsBaseUrl = 'http://10.0.2.2/api/uploads/';

  @override
  void initState() {
    super.initState();
    _fetchTerminals();
  }

  Future<void> _fetchTerminals() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final terminals = await TerminalService.getAllTerminals();
      setState(() {
        _terminals = terminals;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  String _permitUrl(String? filename) {
    if (filename == null || filename.isEmpty) return '';
    return '$_uploadsBaseUrl$filename';
  }

  Future<void> _toggleStatus(Map<String, dynamic> terminal, bool value) async {
    final int id = int.tryParse(terminal['terminalId'].toString()) ?? 0;
    if (id == 0) return;

    final oldStatus = terminal['status'];
    final newStatus = value ? "Active" : "Inactive";

    setState(() {
      terminal['status'] = newStatus; // optimistic update
    });

    try {
      final response = await TerminalService.updateTerminalStatus(
        terminalId: id,
        status: newStatus,
      );

      if (response['success'] != true) {
        throw Exception(response['message'] ?? "Server rejected update");
      }
    } catch (e) {
      if (mounted) {
        setState(() => terminal['status'] = oldStatus); // rollback
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to update status: $e")),
        );
      }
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
                    'Terminals',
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
                        : _errorMessage != null
                        ? _ErrorView(message: _errorMessage!, onRetry: _fetchTerminals)
                        : _terminals.isEmpty
                        ? const Center(
                      child: Text('No terminals found.', style: TextStyle(color: colorBlue)),
                    )
                        : RefreshIndicator(
                      onRefresh: _fetchTerminals,
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: _terminals.length,
                        separatorBuilder: (context, index) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final t = _terminals[index];

                          final terminalName = (t['terminalName'] ?? '').toString();
                          final address = (t['address'] ?? '').toString();
                          final permitFile = (t['businessPermitNum'] ?? '').toString();
                          final status = (t['status'] ?? '').toString();
                          final active = status.toLowerCase() == 'active';
                          final imgUrl = _permitUrl(permitFile);

                          return ListTile(
                            leading: const Icon(Icons.location_on, color: colorBlue),
                            title: Text(
                              terminalName,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Address: $address'),
                                const SizedBox(height: 8),
                                if (imgUrl.isNotEmpty)
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => ImageViewerPage(
                                            imageUrl: imgUrl,
                                            heroTag: 'permit_$index',
                                            title: 'Business Permit',
                                          ),
                                        ),
                                      );
                                    },
                                    child: Hero(
                                      tag: 'permit_$index',
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          imgUrl,
                                          height: 90,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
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
                              ],
                            ),
                            trailing: Switch(
                              value: active,
                              activeColor: colorBlue,
                              onChanged: (val) => _toggleStatus(t, val),
                            ),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
            Text(message, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(backgroundColor: colorBlue, foregroundColor: Colors.white),
            )
          ],
        ),
      ),
    );
  }
}

/// Full-screen, zoomable viewer with Hero transition.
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
              errorBuilder: (c, e, s) =>
              const Text('Failed to load image', style: TextStyle(color: Colors.white70)),
            ),
          ),
        ),
      ),
    );
  }
}
