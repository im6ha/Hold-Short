import 'dart:async';
import 'dart:convert';

import 'package:hold_short/core/config/app_config.dart';
import 'package:http/http.dart' as http;

/// An error returned by the API or while reaching it.
///
/// The backend answers errors as
/// `{"error": {"code": "...", "message": "...", "fields": {"email": "..."}}}`.
class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  static const String networkErrorCode = 'network_error';
  static const String invalidResponseCode = 'invalid_response';

  /// Machine readable, e.g. `invalid_credentials`, `email_taken`.
  final String code;

  /// Human readable, safe to show to the user.
  final String message;

  /// `null` when the server could not be reached.
  final int? statusCode;

  /// Per-field validation messages (`email`, `password`, `nickname`).
  final Map<String, String> fieldErrors;

  bool get isNetworkError => code == networkErrorCode;
  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => 'ApiException($code, $statusCode): $message';
}

/// Small JSON-over-HTTP client for the Hold Short API.
class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? httpClient,
    this.timeout = AppConfig.apiTimeout,
  }) : _http = httpClient ?? http.Client();

  final String baseUrl;
  final Duration timeout;
  final http.Client _http;

  Future<Map<String, dynamic>> get(String path, {String? token}) {
    return _send('GET', path, token: token);
  }

  Future<Map<String, dynamic>> post(
    String path, {
    required Map<String, dynamic> body,
    String? token,
  }) {
    return _send('POST', path, body: body, token: token);
  }

  Future<Map<String, dynamic>> put(
    String path, {
    required Map<String, dynamic> body,
    String? token,
  }) {
    return _send('PUT', path, body: body, token: token);
  }

  Future<Map<String, dynamic>> delete(String path, {String? token}) {
    return _send('DELETE', path, token: token);
  }

  void close() => _http.close();

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    final http.Response response;
    try {
      final encodedBody = body == null ? null : jsonEncode(body);
      final request = switch (method) {
        'GET' => _http.get(uri, headers: headers),
        'POST' => _http.post(uri, headers: headers, body: encodedBody),
        'PUT' => _http.put(uri, headers: headers, body: encodedBody),
        'DELETE' => _http.delete(uri, headers: headers),
        _ => throw ArgumentError.value(method, 'method', 'Unsupported HTTP method'),
      };
      response = await request.timeout(timeout);
    } on TimeoutException {
      throw const ApiException(
        code: ApiException.networkErrorCode,
        message: 'The server took too long to respond. Please try again.',
      );
    } on Exception {
      // SocketException, ClientException, HandshakeException, ...
      throw const ApiException(
        code: ApiException.networkErrorCode,
        message: 'Cannot reach the server. Check your connection and try again.',
      );
    }

    return _decode(response);
  }

  Map<String, dynamic> _decode(http.Response response) {
    Object? json;
    try {
      if (response.bodyBytes.isNotEmpty) {
        json = jsonDecode(utf8.decode(response.bodyBytes));
      }
    } on FormatException {
      json = null;
    }

    final status = response.statusCode;
    if (status >= 200 && status < 300) {
      if (json is Map<String, dynamic>) return json;
      throw ApiException(
        code: ApiException.invalidResponseCode,
        message: 'Unexpected response from the server.',
        statusCode: status,
      );
    }
    throw _errorFrom(status, json);
  }

  ApiException _errorFrom(int status, Object? json) {
    var code = 'http_$status';
    var message = status >= 500
        ? 'The server had a problem. Please try again later.'
        : 'The request failed ($status).';
    final fields = <String, String>{};

    if (json is Map<String, dynamic>) {
      final error = json['error'];
      if (error is Map<String, dynamic>) {
        final serverCode = error['code'];
        final serverMessage = error['message'];
        if (serverCode is String) code = serverCode;
        if (serverMessage is String) message = serverMessage;
        final rawFields = error['fields'];
        if (rawFields is Map) {
          for (final entry in rawFields.entries) {
            if (entry.value is String) fields[entry.key.toString()] = entry.value as String;
          }
        }
      }
    }

    return ApiException(code: code, message: message, statusCode: status, fieldErrors: fields);
  }
}
