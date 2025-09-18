import 'package:flutter/material.dart';
import 'package:vango2/service/terminal_service.dart';
import 'package:vango2/service/van_service.dart';

// Color palette (reuse from main_dashboard.dart)
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class VanPage extends StatefulWidget {
  const VanPage({super.key});

  @override
  State<VanPage> createState() => _VanPageState();
}

class _VanPageState extends State<VanPage> {
  List<Map<String, dynamic>> _vans = [];
  List<Map<String, dynamic>> _terminals = [];
  int? _selectedTerminalId;
  bool _isLoading = true;

  static const String _uploadsBaseUrl = "http://10.0.2.2/api/uploads/";

  @override
  void initState() {
    super.initState();
    _fetchTerminals();
  }

  Future<void> _fetchTerminals() async {
    try {
      final terminalsRaw = await TerminalService.getAllTerminals();

      final terminals = terminalsRaw
          .map<Map<String, dynamic>>((t) => Map<String, dynamic>.from(t))
          .toList();

      setState(() {
        _terminals = terminals;
        if (_terminals.isNotEmpty) {
          _selectedTerminalId =
              int.tryParse(_terminals.first['terminalId'].toString());
        }
      });
      _fetchVans();
    } catch (e) {
      print("Error fetching terminals: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchVans() async {
    setState(() => _isLoading = true);
    try {
      final vansRaw =
      await VanService.fetchVans(terminalId: _selectedTerminalId);

      final vans =
      vansRaw.map<Map<String, dynamic>>((v) => Map<String, dynamic>.from(v)).toList();

      setState(() {
        _vans = vans;
      });
    } catch (e) {
      print("Error fetching vans: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// ✅ Helper widget: Preview and view image
  Widget _imagePreview(String? filename, String heroTag, {String? label}) {
    if (filename == null || filename.isEmpty) {
      return Column(
        children: [
          Container(
            width: 70,
            height: 70,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.black12),
            ),
            child: const Icon(Icons.image_not_supported, color: Colors.grey),
          ),
          if (label != null)
            Text(label, style: const TextStyle(fontSize: 12)),
        ],
      );
    }

    final url = "$_uploadsBaseUrl$filename";
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ImageViewerPage(
                imageUrl: url,
                heroTag: heroTag,
                title: label ?? "Image",
              ),
            ));
          },
          child: Hero(
            tag: heroTag,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                url,
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 70,
                  height: 70,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.black12),
                  ),
                  child: const Icon(Icons.broken_image, color: Colors.grey),
                ),
              ),
            ),
          ),
        ),
        if (label != null)
          Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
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
            padding:
            const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'Vans',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: DropdownButtonFormField<int>(
                    value: _selectedTerminalId,
                    items: _terminals
                        .map((terminal) => DropdownMenuItem<int>(
                      value: int.tryParse(
                          terminal['terminalId'].toString()),
                      child: Text(terminal['terminalName'] ?? ''),
                    ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedTerminalId = value;
                      });
                      _fetchVans();
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                      filled: true,
                      fillColor: Colors.white70,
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
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _vans.isEmpty
                        ? const Center(
                      child: Text('No vans found.',
                          style: TextStyle(color: colorBlue)),
                    )
                        : ListView.separated(
                      itemCount: _vans.length,
                      separatorBuilder: (context, index) =>
                      const Divider(),
                      itemBuilder: (context, index) {
                        final van = _vans[index];
                        return ListTile(
                          title: Text(
                            'Plate Number: ${van['plateNum']}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  _imagePreview(
                                      van['ORNum']?.toString(),
                                      'or_$index',
                                      label: "OR"),
                                  const SizedBox(width: 12),
                                  _imagePreview(
                                      van['CRNum']?.toString(),
                                      'cr_$index',
                                      label: "CR"),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Cooperative: ${van['cooperative']}\n'
                                    'Quantity: ${van['quantity']}\n'
                                    'Terminal: ${van['terminalName'] ?? 'N/A'}\n'
                                    'Status: ${van['status']}',
                              ),
                            ],
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          tileColor: Colors.white,
                          isThreeLine: true,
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

/// ✅ Full-screen Image Viewer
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
              errorBuilder: (c, e, s) => const Text(
                'Failed to load image',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
