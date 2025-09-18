import 'package:flutter/material.dart';
import 'package:vango2/service/driver_service.dart' show DriverService;
import 'package:vango2/service/terminal_service.dart' show TerminalService;

// Color palette (reuse from main_dashboard.dart)
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class DriverPage extends StatefulWidget {
  const DriverPage({super.key});

  @override
  State<DriverPage> createState() => _DriverPageState();
}

class _DriverPageState extends State<DriverPage> {
  List<Map<String, dynamic>> _drivers = [];
  List<Map<String, dynamic>> _terminals = [];
  int? _selectedTerminalId;
  bool _isLoading = true;

  static const String _uploadsBaseUrl = "http://10.0.2.2/api/uploads/"; // 👈 your uploads folder

  @override
  void initState() {
    super.initState();
    _fetchTerminals();
  }

  Future<void> _fetchTerminals() async {
    try {
      final terminals = await TerminalService.getAllTerminals();
      setState(() {
        _terminals = terminals;
        if (_terminals.isNotEmpty) {
          _selectedTerminalId = _terminals.first['terminalId'] as int;
        }
      });
      _fetchDrivers();
    } catch (e) {
      print("Error fetching terminals: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchDrivers() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final drivers = await DriverService.getDrivers(
        terminalId: _selectedTerminalId,
      );
      setState(() {
        _drivers = drivers;
      });
    } catch (e) {
      print("Error: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// ✅ Helper: Build image widget with tap-to-view
  Widget _imagePreview(String? filename, String heroTag, {double size = 80}) {
    if (filename == null || filename.isEmpty) {
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black12),
        ),
        child: const Icon(Icons.image_not_supported, color: Colors.grey),
      );
    }

    final url = '$_uploadsBaseUrl$filename';
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ImageViewerPage(
              imageUrl: url,
              heroTag: heroTag,
              title: "Driver Document",
            ),
          ),
        );
      },
      child: Hero(
        tag: heroTag,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            url,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: size,
              height: size,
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
                    'Drivers',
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
                      value: terminal['terminalId'] as int,
                      child: Text(terminal['terminalName'] ?? ''),
                    ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedTerminalId = value;
                      });
                      _fetchDrivers();
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                        borderSide: BorderSide(color: Colors.black),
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
                        : _drivers.isEmpty
                        ? const Center(
                        child: Text('No drivers found.', style: TextStyle(color: colorBlue)))
                        : ListView.separated(
                      itemCount: _drivers.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final driver = _drivers[index];
                        return ListTile(
                          leading: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _imagePreview(driver['licenseNumber']?.toString(),
                                  'license_${driver['driverId'] ?? index}'),
                              const SizedBox(width: 6),
                              _imagePreview(driver['membershipIDNumber']?.toString(),
                                  'membership_${driver['driverId'] ?? index}'),
                            ],
                          ),
                          title: Text(
                            '${driver['firstname'] ?? 'N/A'} ${driver['lastname'] ?? 'N/A'}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Username: ${driver['username'] ?? 'N/A'}\n'
                                'Van Plate Number: ${driver['van'] ?? 'N/A'}\n'
                                'Cooperative: ${driver['cooperative'] ?? 'N/A'}\n'
                                'Terminal: ${driver['terminal'] ?? 'N/A'}\n'
                                'Status: ${driver['status'] ?? 'N/A'}',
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

/// ✅ Full-screen zoomable viewer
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
