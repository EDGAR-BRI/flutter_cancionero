import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/app_config.dart';

class ApiClient {
  ApiClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final http.Client _http;

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = Uri.parse(AppConfig.apiBaseUrl);

    final normalizedBasePath = base.path.endsWith('/')
        ? base.path.substring(0, base.path.length - 1)
        : base.path;

    final normalizedEndpointPath = path.startsWith('/') ? path : '/$path';

    return base.replace(
      path:
          '$normalizedBasePath${AppConfig.apiPrefix}$normalizedEndpointPath',
      queryParameters: query,
    );
  }

  Future<List<dynamic>> getJsonList(
    String path, {
    Map<String, String>? query,
  }) async {
    final uri = _uri(path, query);
    late final http.Response response;
    try {
      response = await _http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: AppConfig.requestTimeoutSeconds));
    } catch (e) {
      throw ApiException(message: 'GET $uri failed: $e');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        statusCode: response.statusCode,
        message: response.body,
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is List) return decoded;
    throw const ApiException(message: 'Expected JSON array');
  }

  Future<Map<String, dynamic>> getJsonObject(
    String path, {
    Map<String, String>? query,
  }) async {
    final uri = _uri(path, query);
    late final http.Response response;
    try {
      response = await _http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: AppConfig.requestTimeoutSeconds));
    } catch (e) {
      throw ApiException(message: 'GET $uri failed: $e');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        statusCode: response.statusCode,
        message: response.body,
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) return decoded;
    throw const ApiException(message: 'Expected JSON object');
  }
}

class ApiException implements Exception {
  const ApiException({this.statusCode, this.message = 'API error'});

  final int? statusCode;
  final String message;

  @override
  String toString() =>
      'ApiException(statusCode: $statusCode, message: $message)';
}
