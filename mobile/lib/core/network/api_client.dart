import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';

/// Error returned by the backend, normalised to one shape
/// (PRD §7.3: consistent error responses).
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  bool get isUnauthorised => statusCode == 401;

  @override
  String toString() => message;
}

/// Thin JSON-over-HTTP client used by every remote repository.
///
/// Expects responses shaped as `{ "data": ... }` or a bare JSON value, and
/// errors shaped as `{ "error": { "message": "...", "code": "..." } }`.
class ApiClient {
  ApiClient({http.Client? httpClient, String? baseUrl})
      : _http = httpClient ?? http.Client(),
        _base = (baseUrl ?? AppConfig.apiBaseUrl) + AppConfig.apiPrefix;

  final http.Client _http;
  final String _base;
  String? _token;

  set token(String? value) => _token = value;

  Map<String, String> _headers({String? idempotencyKey}) => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': ?(_token == null ? null : 'Bearer $_token'),
        'Idempotency-Key': ?idempotencyKey,
      };

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final q = query?.map((k, v) => MapEntry(k, v?.toString()))
      ?..removeWhere((_, v) => v == null);
    return Uri.parse('$_base$path').replace(queryParameters: (q == null || q.isEmpty) ? null : q);
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => _http.get(_uri(path, query), headers: _headers()));

  Future<dynamic> post(String path, {Object? body, String? idempotencyKey}) => _send(() => _http.post(
        _uri(path),
        headers: _headers(idempotencyKey: idempotencyKey),
        body: jsonEncode(body ?? const {}),
      ));

  Future<dynamic> patch(String path, {Object? body}) =>
      _send(() => _http.patch(_uri(path), headers: _headers(), body: jsonEncode(body ?? const {})));

  Future<dynamic> delete(String path) => _send(() => _http.delete(_uri(path), headers: _headers()));

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    final http.Response res;
    try {
      res = await request().timeout(AppConfig.requestTimeout);
    } on TimeoutException {
      throw ApiException('The request timed out. Check your connection and try again.');
    } catch (_) {
      throw ApiException('Unable to reach CareNear. Check your connection and try again.');
    }

    final decoded = res.body.isEmpty ? null : jsonDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (decoded is Map<String, dynamic> && decoded.containsKey('data')) return decoded['data'];
      return decoded;
    }

    final err = decoded is Map<String, dynamic> ? decoded['error'] : null;
    throw ApiException(
      (err is Map ? err['message'] as String? : null) ?? 'Something went wrong (${res.statusCode}).',
      statusCode: res.statusCode,
      code: err is Map ? err['code'] as String? : null,
    );
  }
}
