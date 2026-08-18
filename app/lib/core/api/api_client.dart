import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

typedef UnauthorizedHandler =
    Future<String?> Function();

class ApiClient {
  ApiClient({
    required String baseUrl,
    http.Client? client,
  })  : _baseUrl = baseUrl,
        _client = client ?? http.Client();

  final String _baseUrl;
  final http.Client _client;

  UnauthorizedHandler? _unauthorizedHandler;

  void setUnauthorizedHandler(
    UnauthorizedHandler handler,
  ) {
    _unauthorizedHandler = handler;
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    String? accessToken,
    bool retryOnUnauthorized = true,
  }) {
    return _request(
      method: 'GET',
      path: path,
      accessToken: accessToken,
      retryOnUnauthorized:
          retryOnUnauthorized,
    );
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    required Map<String, dynamic> body,
    String? accessToken,
    bool retryOnUnauthorized = true,
  }) {
    return _request(
      method: 'POST',
      path: path,
      body: body,
      accessToken: accessToken,
      retryOnUnauthorized:
          retryOnUnauthorized,
    );
  }

  Future<Map<String, dynamic>> patchJson(
    String path, {
    required Map<String, dynamic> body,
    String? accessToken,
    bool retryOnUnauthorized = true,
  }) {
    return _request(
      method: 'PATCH',
      path: path,
      body: body,
      accessToken: accessToken,
      retryOnUnauthorized:
          retryOnUnauthorized,
    );
  }

  Future<Map<String, dynamic>> deleteJson(
    String path, {
    String? accessToken,
    bool retryOnUnauthorized = true,
  }) {
    return _request(
      method: 'DELETE',
      path: path,
      accessToken: accessToken,
      retryOnUnauthorized:
          retryOnUnauthorized,
    );
  }

  Future<Map<String, dynamic>> _request({
    required String method,
    required String path,
    Map<String, dynamic>? body,
    String? accessToken,
    required bool retryOnUnauthorized,
  }) async {
    var response = await _send(
      method: method,
      path: path,
      body: body,
      accessToken: accessToken,
    );

    final shouldRefresh =
        response.statusCode == 401 &&
        retryOnUnauthorized &&
        accessToken != null &&
        _unauthorizedHandler != null;

    if (shouldRefresh) {
      final newAccessToken =
          await _unauthorizedHandler!();

      if (newAccessToken != null &&
          newAccessToken.isNotEmpty) {
        response = await _send(
          method: method,
          path: path,
          body: body,
          accessToken:
              newAccessToken,
        );
      }
    }

    return _handleResponse(response);
  }

  Future<http.Response> _send({
    required String method,
    required String path,
    Map<String, dynamic>? body,
    String? accessToken,
  }) {
    final uri =
        Uri.parse('$_baseUrl$path');

    final headers =
        <String, String>{
      'Accept': 'application/json',

      if (body != null)
        'Content-Type':
            'application/json; charset=utf-8',

      if (accessToken != null)
        'Authorization':
            'Bearer $accessToken',
    };

    switch (method) {
      case 'GET':
        return _client.get(
          uri,
          headers: headers,
        );

      case 'POST':
        return _client.post(
          uri,
          headers: headers,
          body: body == null
              ? null
              : jsonEncode(body),
        );

      case 'PATCH':
        return _client.patch(
          uri,
          headers: headers,
          body: body == null
              ? null
              : jsonEncode(body),
        );

      case 'DELETE':
        return _client.delete(
          uri,
          headers: headers,
        );

      default:
        throw ArgumentError(
          'Unsupported HTTP method: $method',
        );
    }
  }

  Map<String, dynamic> _handleResponse(
    http.Response response,
  ) {
    final decoded =
        _decodeResponse(response);

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw ApiException(
        decoded['message'] is String
            ? decoded['message']
                as String
            : '请求失败',
        statusCode:
            response.statusCode,
      );
    }

    return decoded;
  }

  Map<String, dynamic> _decodeResponse(
    http.Response response,
  ) {
    if (response.bodyBytes.isEmpty) {
      return <String, dynamic>{};
    }

    try {
      final decoded = jsonDecode(
        utf8.decode(
          response.bodyBytes,
        ),
      );

      if (decoded is Map) {
        return Map<String, dynamic>.from(
          decoded,
        );
      }
    } catch (_) {
      throw const ApiException(
        '服务器返回格式无效',
      );
    }

    throw const ApiException(
      '服务器返回格式无效',
    );
  }
}