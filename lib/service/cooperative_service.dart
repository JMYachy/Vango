import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class CooperativeService {
  // Prefer HTTPS; keep HTTP as fallback only
  static const String _httpsBase = "https://vangoph.com/api";
  static const String _httpBase  = "http://vangoph.com/api";

  static Uri _u(String base, String path) => Uri.parse("$base/$path");

  /// Robust POST that follows redirects and can fall back to HTTP.
  static Future<http.Response> _postWithRedirects(
      Uri uri, {
        Map<String, String>? body,
        Map<String, String>? headers,
        int maxRedirects = 5,
      }) async {
    http.Response resp = await http.post(uri, body: body, headers: headers);

    int redirects = 0;
    while (redirects < maxRedirects &&
        (resp.statusCode == 301 ||
            resp.statusCode == 302 ||
            resp.statusCode == 303 ||
            resp.statusCode == 307 ||
            resp.statusCode == 308)) {
      final location = resp.headers['location'];
      if (location == null || location.isEmpty) break;

      final next = uri.resolve(location);
      // 303 MUST switch to GET; 301/302 often switch to GET by clients,
      // but we want to re-POST; servers typically send 307/308 to keep the verb.
      final keepMethod = (resp.statusCode == 307 || resp.statusCode == 308);
      if (keepMethod) {
        resp = await http.post(next, body: body, headers: headers);
      } else {
        // 301/302/303 -> do a GET (server may expect that)
        resp = await http.get(next, headers: headers);
      }
      redirects++;
    }
    return resp;
  }

  /// ✅ Add a new cooperative
  static Future<Map<String, dynamic>> addCooperative({
    required String name,
    required String address,
    String status = "Active",
  }) async {
    final payload = {
      'name': name,
      'address': address,
      'status': status,
    };

    // Always try HTTPS first
    final headers = {
      'Accept': 'application/json',
      // default form encoding is fine for PHP
    };

    try {
      // Try HTTPS with redirect handling
      http.Response r = await _postWithRedirects(
        _u(_httpsBase, "add_cooperative.php"),
        body: payload,
        headers: headers,
      );

      // If the server responded with non-200 after redirects, try HTTP fallback
      if (r.statusCode != 200) {
        // Only fall back if network is reachable but HTTPS path failed semantically
        final r2 = await _postWithRedirects(
          _u(_httpBase, "add_cooperative.php"),
          body: payload,
          headers: headers,
        );
        r = r2;
      }

      if (r.statusCode != 200) {
        throw HttpException("HTTP ${r.statusCode}: ${r.body}");
      }

      final data = _safeJson(r.body);
      return {
        "success": data["success"] == true,
        "message": data["message"] ?? "Unknown response",
      };
    } on SocketException catch (e) {
      // If HTTPS socket fails, try HTTP once
      final r = await _postWithRedirects(
        _u(_httpBase, "add_cooperative.php"),
        body: payload,
        headers: headers,
      );
      if (r.statusCode != 200) {
        throw HttpException("HTTP ${r.statusCode}: ${r.body}");
      }
      final data = _safeJson(r.body);
      return {
        "success": data["success"] == true,
        "message": data["message"] ?? "Unknown response",
      };
    }
  }

  /// ✅ Get all cooperatives
  static Future<List<Map<String, dynamic>>> getCooperatives() async {
    try {
      http.Response r = await http.get(
        _u(_httpsBase, "get_cooperatives.php"),
        headers: const {'Accept': 'application/json'},
      );

      if (r.statusCode != 200) {
        // Try HTTP fallback
        r = await http.get(
          _u(_httpBase, "get_cooperatives.php"),
          headers: const {'Accept': 'application/json'},
        );
      }
      if (r.statusCode != 200) {
        throw HttpException("HTTP ${r.statusCode}");
      }
      final data = _safeJson(r.body);
      if (data["success"] == true && data["cooperatives"] is List) {
        return (data["cooperatives"] as List).map<Map<String, dynamic>>((e) {
          final m = Map<String, dynamic>.from(e as Map);
          return {
            "cooperativeId": int.tryParse(m["cooperativeId"].toString()) ?? 0,
            "name": (m["name"] ?? m["cooperativeName"] ?? "").toString(),
            "address": (m["address"] ?? "N/A").toString(),
            "status": (m["status"] ?? "Unknown").toString(),
          };
        }).toList();
      }
      throw Exception(data["message"] ?? "Failed to load cooperatives");
    } on SocketException {
      // HTTP fallback on network edge case
      final r = await http.get(
        _u(_httpBase, "get_cooperatives.php"),
        headers: const {'Accept': 'application/json'},
      );
      if (r.statusCode != 200) {
        throw HttpException("HTTP ${r.statusCode}");
      }
      final data = _safeJson(r.body);
      if (data["success"] == true && data["cooperatives"] is List) {
        return (data["cooperatives"] as List).map<Map<String, dynamic>>((e) {
          final m = Map<String, dynamic>.from(e as Map);
          return {
            "cooperativeId": int.tryParse(m["cooperativeId"].toString()) ?? 0,
            "name": (m["name"] ?? m["cooperativeName"] ?? "").toString(),
            "address": (m["address"] ?? "N/A").toString(),
            "status": (m["status"] ?? "Unknown").toString(),
          };
        }).toList();
      }
      throw Exception(data["message"] ?? "Failed to load cooperatives");
    }
  }

  /// ✅ Get cooperatives by terminalId (if your schema supports it)
  static Future<List<Map<String, dynamic>>> getCooperativesByTerminal(
      int terminalId) async {
    try {
      final uriHttps =
      _u(_httpsBase, "get_cooperatives.php").replace(queryParameters: {
        "terminalId": terminalId.toString(),
      });

      http.Response r = await http.get(uriHttps, headers: const {'Accept': 'application/json'});

      if (r.statusCode != 200) {
        final uriHttp =
        _u(_httpBase, "get_cooperatives.php").replace(queryParameters: {
          "terminalId": terminalId.toString(),
        });
        r = await http.get(uriHttp, headers: const {'Accept': 'application/json'});
      }

      if (r.statusCode != 200) {
        throw HttpException("HTTP ${r.statusCode}");
      }

      final data = _safeJson(r.body);
      if (data["success"] == true && data["cooperatives"] is List) {
        return (data["cooperatives"] as List).map<Map<String, dynamic>>((e) {
          final m = Map<String, dynamic>.from(e as Map);
          return {
            "cooperativeId": int.tryParse(m["cooperativeId"].toString()) ?? 0,
            "name": (m["name"] ?? m["cooperativeName"] ?? "").toString(),
            "address": (m["address"] ?? "N/A").toString(),
            "status": (m["status"] ?? "Unknown").toString(),
          };
        }).toList();
      }

      // If backend fell back to "all" due to schema, still return list.
      if (data["success"] == true && data["cooperatives"] is List) {
        return List<Map<String, dynamic>>.from(
            (data["cooperatives"] as List).map((e) => Map<String, dynamic>.from(e)));
      }

      throw Exception(data["message"] ?? "Failed to load cooperatives");
    } on SocketException {
      // HTTP fallback on network edge case
      final uriHttp =
      _u(_httpBase, "get_cooperatives.php").replace(queryParameters: {
        "terminalId": terminalId.toString(),
      });
      final r =
      await http.get(uriHttp, headers: const {'Accept': 'application/json'});
      if (r.statusCode != 200) {
        throw HttpException("HTTP ${r.statusCode}");
      }
      final data = _safeJson(r.body);
      if (data["success"] == true && data["cooperatives"] is List) {
        return (data["cooperatives"] as List).map<Map<String, dynamic>>((e) {
          final m = Map<String, dynamic>.from(e as Map);
          return {
            "cooperativeId": int.tryParse(m["cooperativeId"].toString()) ?? 0,
            "name": (m["name"] ?? m["cooperativeName"] ?? "").toString(),
            "address": (m["address"] ?? "N/A").toString(),
            "status": (m["status"] ?? "Unknown").toString(),
          };
        }).toList();
      }
      throw Exception(data["message"] ?? "Failed to load cooperatives");
    }
  }

  /// Small helper to safely parse JSON (detects HTML/redirects)
  static Map<String, dynamic> _safeJson(String body) {
    final trimmed = body.trimLeft();
    if (!trimmed.startsWith('{') && !trimmed.startsWith('[')) {
      throw const FormatException('Server did not return JSON');
    }
    final data = json.decode(body);
    if (data is Map<String, dynamic>) return data;
    return {"success": false, "message": "Unexpected response"};
  }

  /// Alias so UI can call `fetchCooperatives()` too
  static Future<List<Map<String, dynamic>>> fetchCooperatives() =>
      getCooperatives();
}
