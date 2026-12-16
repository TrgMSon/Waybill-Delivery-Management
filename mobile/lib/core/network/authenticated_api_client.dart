import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:mobile/config/api_config.dart';
import 'package:mobile/features/auth/service/auth_service.dart';

class AuthenticatedApiClient {
  AuthenticatedApiClient({AuthService? authService})
    : _authService = authService ?? AuthService();

  final AuthService _authService;

  Future<Map<String, dynamic>> getJson(Uri uri) {
    return _requestJson(uri);
  }

  Future<Map<String, dynamic>> _requestJson(Uri uri) async {
    final accessToken = await _authService.getAccessToken();
    if (accessToken == null || accessToken.isEmpty) {
      throw const ApiClientException(
        'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
      );
    }

    var headers = {
      'Accept': 'application/json',
      'Authorization': 'Bearer $accessToken',
    };
    var response = await _sendGet(uri, headers);

    if (response.statusCode == 401) {
      final refreshedToken = await _refreshAccessToken();
      if (refreshedToken == null) {
        throw const ApiClientException(
          'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
        );
      }
      headers = {...headers, 'Authorization': 'Bearer $refreshedToken'};
      response = await _sendGet(uri, headers);
    }

    final Object? decoded;
    try {
      decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    } on FormatException {
      throw ApiClientException(
        'Máy chủ trả về dữ liệu không hợp lệ (HTTP ${response.statusCode}).',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic>
          ? decoded['message']?.toString()
          : null;
      throw ApiClientException(
        message ?? 'Không thể tải dữ liệu (HTTP ${response.statusCode}).',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'Dữ liệu API không hợp lệ: nội dung không đúng định dạng.',
      );
    }
    if (decoded['success'] == false) {
      throw ApiClientException(
        decoded['message']?.toString() ?? 'Không thể tải dữ liệu.',
      );
    }

    final data = decoded['data'];
    return data is Map<String, dynamic> ? data : decoded;
  }

  Future<String?> _refreshAccessToken() async {
    try {
      return await _authService.refreshAccessToken();
    } on SocketException {
      throw const ApiClientException(
        'Không thể kết nối máy chủ. Vui lòng kiểm tra mạng.',
      );
    } on http.ClientException {
      throw const ApiClientException(
        'Không thể kết nối máy chủ. Vui lòng kiểm tra mạng.',
      );
    } on TimeoutException {
      throw const ApiClientException(
        'Máy chủ phản hồi quá lâu. Vui lòng thử lại.',
      );
    }
  }

  Future<http.Response> _sendGet(Uri uri, Map<String, String> headers) async {
    try {
      return await http
          .get(uri, headers: headers)
          .timeout(ApiConfig.connectTimeout);
    } on SocketException {
      throw const ApiClientException(
        'Không thể kết nối máy chủ. Vui lòng kiểm tra mạng.',
      );
    } on http.ClientException {
      throw const ApiClientException(
        'Không thể kết nối máy chủ. Vui lòng kiểm tra mạng.',
      );
    } on TimeoutException {
      throw const ApiClientException(
        'Máy chủ phản hồi quá lâu. Vui lòng thử lại.',
      );
    }
  }
}

class ApiClientException implements Exception {
  const ApiClientException(this.message);

  final String message;

  @override
  String toString() => message;
}
