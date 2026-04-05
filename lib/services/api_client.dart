import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  final Map<String, dynamic>? errors;

  ApiException({
    required this.statusCode,
    required this.message,
    this.errors,
  });

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  // Set this to a sign-out callback in main.dart so 401s clean up auth state.
  static void Function()? onUnauthorized;

  String? _authToken;
  final String _baseUrl = AppConfig.apiBaseUrl;

  void setAuthToken(String? token) {
    _authToken = token;
  }

  Map<String, String> get _headers {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  Future<Map<String, dynamic>> get(String endpoint,
      {Map<String, String>? queryParams}) async {
    try {
      var uri = Uri.parse('$_baseUrl$endpoint');
      if (queryParams != null && queryParams.isNotEmpty) {
        uri = uri.replace(queryParameters: queryParams);
      }

      final response = await http.get(uri, headers: _headers);
      return _handleResponse(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        statusCode: 0,
        message: _getNetworkErrorMessage(e),
      );
    }
  }

  Future<http.Response> getBytes(String endpoint,
      {Map<String, String>? queryParams}) async {
    try {
      var uri = Uri.parse('$_baseUrl$endpoint');
      if (queryParams != null && queryParams.isNotEmpty) {
        uri = uri.replace(queryParameters: queryParams);
      }

      final response = await http.get(uri, headers: _headers);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response;
      }
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Failed to download file (status: ${response.statusCode})',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        statusCode: 0,
        message: _getNetworkErrorMessage(e),
      );
    }
  }

  Future<Map<String, dynamic>> post(String endpoint,
      {Map<String, dynamic>? body}) async {
    try {
      final uri = Uri.parse('$_baseUrl$endpoint');
      final encodedBody = body != null ? jsonEncode(body) : null;

      final response = await http.post(
        uri,
        headers: _headers,
        body: encodedBody,
      );

      return _handleResponse(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        statusCode: 0,
        message: _getNetworkErrorMessage(e),
      );
    }
  }

  Future<Map<String, dynamic>> put(String endpoint,
      {Map<String, dynamic>? body}) async {
    try {
      final uri = Uri.parse('$_baseUrl$endpoint');
      final response = await http.put(
        uri,
        headers: _headers,
        body: body != null ? jsonEncode(body) : null,
      );
      return _handleResponse(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        statusCode: 0,
        message: _getNetworkErrorMessage(e),
      );
    }
  }

  Future<Map<String, dynamic>> patch(String endpoint,
      {Map<String, dynamic>? body}) async {
    try {
      final uri = Uri.parse('$_baseUrl$endpoint');
      final response = await http.patch(
        uri,
        headers: _headers,
        body: body != null ? jsonEncode(body) : null,
      );
      return _handleResponse(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        statusCode: 0,
        message: _getNetworkErrorMessage(e),
      );
    }
  }

  Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final uri = Uri.parse('$_baseUrl$endpoint');
      final response = await http.delete(uri, headers: _headers);
      return _handleResponse(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        statusCode: 0,
        message: _getNetworkErrorMessage(e),
      );
    }
  }

  String _getNetworkErrorMessage(Object e) {
    final errorStr = e.toString();
    if (errorStr.contains('XMLHttpRequest') || errorStr.contains('NetworkError')) {
      return 'Unable to connect to server. Please check your connection.';
    } else if (errorStr.contains('ClientException')) {
      return 'Connection failed. Please try again.';
    } else if (errorStr.contains('SocketException')) {
      return 'Network error. Please check your internet connection.';
    } else if (errorStr.contains('HandshakeException')) {
      return 'Secure connection failed. Please try again.';
    }
    return 'Connection error. Please try again.';
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    Map<String, dynamic> body = {};

    // Handle empty response body.
    if (response.body.isEmpty) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return body;
      }
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Empty response from server (status: ${response.statusCode})',
      );
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        body = decoded;
      } else {
        if (response.statusCode >= 200 && response.statusCode < 300) {
          throw ApiException(
            statusCode: response.statusCode,
            message: 'Unexpected response format (not a JSON object)',
          );
        }
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final preview = response.body.length > 100
            ? response.body.substring(0, 100)
            : response.body;
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Failed to parse JSON response: $preview',
        );
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    // Fire the sign-out hook on 401 so the shell can clear auth state.
    if (response.statusCode == 401) {
      onUnauthorized?.call();
    }

    String message = body['message'] as String? ??
        body['error_description'] as String? ??
        body['error'] as String? ??
        '';
    final validationErrors = body['errors'];
    if (message.isEmpty && validationErrors is Map<String, dynamic>) {
      for (final value in validationErrors.values) {
        if (value is List && value.isNotEmpty && value.first is String) {
          message = value.first as String;
          break;
        }
        if (value is String && value.isNotEmpty) {
          message = value;
          break;
        }
      }
    }
    if (message.isEmpty) {
      message = 'Request failed with status: ${response.statusCode}';
      if (response.statusCode == 404) {
        message = 'Endpoint not found (404).';
      } else if (response.statusCode >= 500) {
        message = 'Server error (${response.statusCode}). Please contact support.';
      }
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: message,
      errors: body['errors'] as Map<String, dynamic>?,
    );
  }
}
