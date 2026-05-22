import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:loyaltytruck/config/app_config.dart';

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<dynamic> get(String path) async {
    try {
      final response = await _client.get(
        AppConfig.apiUri(path),
        headers: _headersFor(path),
      );
      return _handleResponse(response);
    } catch (error) {
      debugPrint('GET $path failed: $error');
      rethrow;
    }
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    try {
      final response = await _client.post(
        AppConfig.apiUri(path),
        headers: _headersFor(path, includeContentType: true),
        body: jsonEncode(body),
      );
      return _handleResponse(response);
    } catch (error) {
      debugPrint('POST $path failed: $error');
      rethrow;
    }
  }

  Map<String, String> _headersFor(
    String path, {
    bool includeContentType = false,
  }) {
    final headers = <String, String>{};

    if (includeContentType) {
      headers['Content-Type'] = 'application/json';
    }

    if (path.startsWith('/api/v1')) {
      headers['authorization'] = 'Bearer ${AppConfig.apiBearerToken}';
    }

    return headers;
  }

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return null;
      }

      return jsonDecode(response.body);
    }

    debugPrint('API error ${response.statusCode}: ${response.body}');
    throw Exception('Request failed with status ${response.statusCode}');
  }
}
