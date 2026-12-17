import 'dart:async';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final bool isUnauthorized;
  const ApiException(this.message, {this.isUnauthorized = false});
}

class ApiClient {
  static const _base = 'http://localhost:5080';
  static const _timeout = Duration(seconds: 10);
  static const _tokenKey = 'jwt_token';

  final _storage = const FlutterSecureStorage();

  Future<String?> readToken() => _storage.read(key: _tokenKey);
  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);
  Future<void> deleteToken() => _storage.delete(key: _tokenKey);

  Future<dynamic> get(String path) => _send('GET', path);

  Future<dynamic> post(String path, Map<String, dynamic> body,
          {bool auth = true}) =>
      _send('POST', path, body: body, auth: auth);

  Future<dynamic> put(String path, Map<String, dynamic> body) =>
      _send('PUT', path, body: body);

  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    try {
      final token = auth ? await readToken() : null;
      final headers = <String, String>{
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };
      final uri = Uri.parse('$_base$path');

      final http.Response res;
      switch (method) {
        case 'GET':
          res = await http.get(uri, headers: headers).timeout(_timeout);
        case 'POST':
          res = await http
              .post(uri, headers: headers, body: jsonEncode(body))
              .timeout(_timeout);
        case 'PUT':
          res = await http
              .put(uri, headers: headers, body: jsonEncode(body))
              .timeout(_timeout);
        case 'DELETE':
          res = await http.delete(uri, headers: headers).timeout(_timeout);
        default:
          throw ApiException('Unsupported HTTP method: $method');
      }

      if (res.statusCode == 401) {
        throw const ApiException(
          'Session expired. Please log in again.',
          isUnauthorized: true,
        );
      }
      if (res.statusCode == 404) return null;
      if (res.statusCode >= 400) throw ApiException(_parseError(res.body));
      if (res.body.isEmpty) return null;
      return jsonDecode(res.body);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Request timed out. Check your connection.');
    } catch (_) {
      throw const ApiException('Network error. Check your connection.');
    }
  }

  String _parseError(String body) {
    try {
      final map = jsonDecode(body) as Map<String, dynamic>;
      return (map['detail'] ?? map['title'] ?? 'Request failed').toString();
    } catch (_) {
      return 'Request failed';
    }
  }
}
