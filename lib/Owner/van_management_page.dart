import 'package:flutter/material.dart';
import '../service/van_service.dart';
import 'add_van_page.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class VanManagementPage extends StatefulWidget {
  final int terminalId;
  final String terminalName;

  const VanManagementPage({
    super.key,
    required this.terminalId,
    required this.terminalName,
  });

  @override
  State<VanManagementPage> createState() => _VanManagementPageState();
}

class _VanManagementPageState extends State<VanManagementPage> {
  List<Map<String, dynamic>> _vans = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchVans();
  }

  Future<void> _fetchVans() async {
    setState(() => _loading = true);
    try {
      final vans = await VanService.fetchVans(terminalId: widget.terminalId);
      if (!mounted) return;
      setState(() => _vans = vans);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching vans: $e")),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addVan() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddVanPage(
          terminalId: widget.terminalId,
          terminalName: widget.terminalName,
        ),
      ),
    );
    _fetchVans();
  }

  Future<void> _toggleStatus(int index, bool active) async {
    final van = _vans[index];
    final id = int.tryParse(van['vanId']?.toString() ?? '') ?? 0;
    if (id == 0) return;

    final prev = van['status']?.toString() ?? 'Active';
    setState(() => _vans[index]['status'] = active ? 'Active' : 'Inactive');

    try {
      final ok = await VanService.setVanStatus(vanId: id, active: active);
      if (!ok) throw Exception("Server returned failure");
    } catch (e) {
      if (!mounted) return;
      setState(() => _vans[index]['status'] = prev);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update status: $e")),
      );
    }
  }

  bool _looksLikeImagePath(String? p) {
    if (p == null) return false;
    final s = p.toLowerCase();
    return s.contains('uploads/') ||
        s.endsWith('.png') ||
        s.endsWith('.jpg') ||
        s.endsWith('.jpeg') ||
        s.endsWith('.webp');
  }

  // Open fullscreen, zoomable viewer
  void _viewImage(String rawPath, {String? title}) {
    final url = VanService.fileUrl(rawPath);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ImageViewerPage(
          url: url,
          title: title ?? 'Image',
          heroTag: rawPath, // stable, unique enough per row
        ),
      ),
    );
  }

  // Thumbnail with tap-to-view + Hero transition
  Widget _thumb(String? rawPath, {String? label}) {
    final path = (rawPath ?? '').trim();
    final isImg = path.isNotEmpty && _looksLikeImagePath(path);

    if (!isImg) return _placeholderBox();

    return InkWell(
      onTap: () => _viewImage(path, title: label),
      child: Hero(
        tag: path,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            VanService.fileUrl(path),
            width: 92,
            height: 64,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _placeholderBox(icon: Icons.broken_image),
          ),
        ),
      ),
    );
  }

  Widget _placeholderBox({IconData icon = Icons.image}) => Container(
    width: 92,
    height: 64,
    decoration: BoxDecoration(
      color: Colors.grey[200],
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.black12),
    ),
    alignment: Alignment.center,
    child: Icon(icon, color: Colors.grey),
  );

  Widget _infoLine(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 2),
    child: RichText(
      text: TextSpan(
        style: const TextStyle(color: Colors.black87, fontSize: 13.5),
        children: [
          TextSpan(text: '$label: ', style: const TextStyle(fontWeight: FontWeight.w600)),
          TextSpan(text: value),
        ],
      ),
    ),
  );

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
                    'Manage Vans',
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
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
                      ],
                    ),
                    child: _loading
                        ? const Center(child: CircularProgressIndicator(color: colorBlue))
                        : _vans.isEmpty
                        ? const Center(
                      child: Text('No vans found.', style: TextStyle(color: colorBlue)),
                    )
                        : RefreshIndicator(
                      onRefresh: _fetchVans,
                      child: ListView.separated(
                        itemCount: _vans.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final v = _vans[index];
                          final plate    = (v['plateNum'] ?? '').toString();
                          final orPath   = (v['ORNum'] ?? '').toString();
                          final crPath   = (v['CRNum'] ?? '').toString();
                          final coop     = (v['cooperative'] ?? '').toString();
                          final qty      = (v['quantity'] ?? '').toString();
                          final terminal = (v['terminalName'] ?? '').toString();
                          final status   = (v['status'] ?? 'Active').toString();
                          final active   = status.toLowerCase() == 'active';

                          return Card(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Chip(
                                        label: Text(plate.isEmpty ? 'No Plate' : plate),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          coop.isEmpty ? '—' : coop,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            active ? 'Active' : 'Inactive',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: active ? Colors.green : Colors.red,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Switch(
                                            value: active,
                                            activeColor: colorBlue,
                                            onChanged: (val) => _toggleStatus(index, val),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),

                                  // OR/CR previews — tap to view
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 12,
                                    children: [
                                      _thumb(orPath, label: 'OR'),
                                      _thumb(crPath, label: 'CR'),
                                    ],
                                  ),

                                  const SizedBox(height: 10),
                                  _infoLine('Quantity', qty),
                                  _infoLine('Terminal', terminal),
                                  _infoLine('Status', status),
                                ],
                              ),
                            ),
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
      floatingActionButton: FloatingActionButton(
        onPressed: _addVan,
        backgroundColor: colorBlue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

/// Simple fullscreen, zoomable image viewer with Hero transition.
class ImageViewerPage extends StatelessWidget {
  final String url;
  final String title;
  final String? heroTag;

  const ImageViewerPage({
    super.key,
    required this.url,
    this.title = 'Image',
    this.heroTag,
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
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          child: Hero(
            tag: heroTag ?? url,
            child: Image.network(
              url,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
              const Icon(Icons.broken_image, color: Colors.white70, size: 72),
            ),
          ),
        ),
      ),
    );
  }
}
