import 'dart:convert';
import 'package:http/http.dart' as http;

class ViewFaresService {
  /// If Apache runs on 8080, change to: 'http://10.0.2.2:8080/api'
  static const String _base = 'http://vangoph.com/api';

  static Uri _u(String path, [Map<String, String>? qp]) {
    final base = _base.endsWith('/') ? _base.substring(0, _base.length - 1) : _base;
    final uri = Uri.parse('$base/$path');
    return qp == null ? uri : uri.replace(queryParameters: qp);
  }

  /// Get all terminals (expects { success: true, terminal: [...] })
  static Future<List<Map<String, dynamic>>> getTerminals() async {
    final resp = await http.get(_u('get_all_terminals.php'), headers: const {'Accept': 'application/json'});
    if (resp.statusCode != 200) {
      throw Exception('HTTP ${resp.statusCode}');
    }
    final data = jsonDecode(utf8.decode(resp.bodyBytes));
    if (data is! Map || data['success'] != true) {
      throw Exception(data is Map ? (data['message'] ?? 'Failed to load terminals') : 'Bad response');
    }
    final List list = (data['terminal'] ?? data['data']) as List? ?? const [];
    return list.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  /// Get unique destinations for a terminal by reading fares and extracting destination names
  /// (expects { success: true, data: [...] } from get_fares.php)
  static Future<List<String>> getDestinations(int terminalId) async {
    final resp = await http.get(
      _u('get_fares.php', {'terminalId': terminalId.toString()}),
      headers: const {'Accept': 'application/json'},
    );
    if (resp.statusCode != 200) throw Exception('HTTP ${resp.statusCode}');
    final data = jsonDecode(utf8.decode(resp.bodyBytes));
    if (data is! Map || data['success'] != true) {
      throw Exception(data is Map ? (data['message'] ?? 'Failed to load destinations') : 'Bad response');
    }
    final List fares = (data['data'] ?? data['fares']) as List? ?? const [];
    final set = <String>{};
    for (final row in fares) {
      final dest = (row as Map)['destination']?.toString() ?? '';
      if (dest.isNotEmpty) set.add(dest);
    }
    final list = set.toList()..sort();
    return list;
  }

  /// Get fares for a terminal, optionally filtered by destination
  /// (expects { success: true, data: [...] } from get_fares.php)
  static Future<List<Map<String, dynamic>>> getFares(int terminalId, String? destination) async {
    final qp = <String, String>{'terminalId': terminalId.toString()};
    if (destination != null && destination.isNotEmpty) {
      qp['destination'] = destination;
    }

    final resp = await http.get(
      _u('get_fares.php', qp),
      headers: const {'Accept': 'application/json'},
    );
    if (resp.statusCode != 200) throw Exception('HTTP ${resp.statusCode}');
    final data = jsonDecode(utf8.decode(resp.bodyBytes));
    if (data is! Map || data['success'] != true) {
      throw Exception(data is Map ? (data['message'] ?? 'Failed to load fares') : 'Bad response');
    }
    final List fares = (data['data'] ?? data['fares']) as List? ?? const [];
    return fares.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
}
