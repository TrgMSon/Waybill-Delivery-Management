import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:mobile/config/api_config.dart';
import 'package:mobile/features/auth/models/auth_response.dart';
import 'package:mobile/utils/app_preferences.dart';

class AuthService {
  static const String _keyAccessToken = 'accessToken';
  static const String _keyRefreshToken = 'refreshToken';

  final FlutterSecureStorage _secureStorage;
  final http.Client? _httpClient;
  Future<String?>? _refreshInProgress;

  AuthService({FlutterSecureStorage? secureStorage, http.Client? client})
    : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
      _httpClient = client;

  String? _extractCookieValue(String? setCookieHeader, String cookieName) {
    if (setCookieHeader == null || setCookieHeader.isEmpty) return null;
    final parts = setCookieHeader.split(';');
    for (final part in parts) {
      final trimed = part.trim();
      final prefix = '$cookieName=';
      if (trimed.startsWith(prefix)) {
        final value = trimed.substring(prefix.length);
        return value.isNotEmpty ? value : null;
      }
    }
    return null;
  }

  Future<AuthResponse> login(String email, String password) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/auth/login');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email.trim(),
              'password': password,
              'clientType': 'MOBILE_DRIVER',
            }),
          )
          .timeout(ApiConfig.connectTimeout);

      final decoded = res.body.isNotEmpty ? jsonDecode(res.body) : null;
      final Map<String, dynamic>? rootMap = decoded is Map<String, dynamic>
          ? decoded
          : null;

      final bool apiSuccess = rootMap?['success'] is bool
          ? rootMap!['success'] as bool
          : (res.statusCode >= 200 && res.statusCode < 300);

      final Map<String, dynamic>? dataMap =
          rootMap?['data'] is Map<String, dynamic>
          ? rootMap!['data'] as Map<String, dynamic>
          : null;
      if (res.statusCode >= 200 &&
          res.statusCode < 300 &&
          apiSuccess &&
          dataMap != null) {
        final accessToken = dataMap['accessToken'] as String?;
        final role = dataMap['role'] as String?;
        final userJson = dataMap['userResponse'];

        final refreshToken =
            (dataMap['refreshToken'] as String?) ??
            _extractCookieValue(res.headers['set-cookie'], 'refresh_token');

        if (accessToken == null || accessToken.isEmpty) {
          return const AuthResponse(
            success: false,
            message: 'Phiên đăng nhập không hợp lệ',
          );
        }

        await _secureStorage.write(key: _keyAccessToken, value: accessToken);
        if (refreshToken != null && refreshToken.isNotEmpty) {
          await _secureStorage.write(
            key: _keyRefreshToken,
            value: refreshToken,
          );
        }

        final prefs = await AppPreferences.getInstance();
        if (role != null) {
          await prefs.setRole(role);
        }
        if (userJson != null) {
          await prefs.setUserJson(jsonEncode(userJson));
        }

        return AuthResponse(
          success: true,
          message: rootMap?['message']?.toString() ?? 'Đăng nhập thành công',
          role: role,
        );
      }

      final errorMsg =
          rootMap?['message']?.toString() ??
          (res.body.isNotEmpty ? res.body : 'Đăng nhập thất bại');
      return AuthResponse(success: false, message: errorMsg);
    } catch (_) {
      return const AuthResponse(success: false, message: 'Lỗi kết nối');
    }
  }

  Future<String?> getAccessToken() => _secureStorage.read(key: _keyAccessToken);

  Future<String?> getRefreshToken() =>
      _secureStorage.read(key: _keyRefreshToken);

  Future<String?> refreshAccessToken() {
    return _refreshInProgress ??= _refreshAccessToken().whenComplete(() {
      _refreshInProgress = null;
    });
  }

  Future<String?> _refreshAccessToken() async {
    final refreshToken = await getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;

    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/auth/refresh-token'),
          headers: {'Cookie': 'refresh_token=$refreshToken'},
        )
        .timeout(ApiConfig.connectTimeout);

    if (response.statusCode == 401) return null;
    final decoded = response.body.isNotEmpty ? jsonDecode(response.body) : null;
    final rootMap = decoded is Map<String, dynamic> ? decoded : null;
    final dataMap = rootMap?['data'] is Map<String, dynamic>
        ? rootMap!['data'] as Map<String, dynamic>
        : null;
    final apiSuccess = rootMap?['success'] is bool
        ? rootMap!['success'] as bool
        : response.statusCode >= 200 && response.statusCode < 300;
    if (!apiSuccess ||
        response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw FormatException(
        rootMap?['message']?.toString() ?? 'Không thể làm mới phiên đăng nhập.',
      );
    }

    final accessToken = dataMap?['accessToken'] as String?;
    final rotatedRefreshToken = _extractCookieValue(
      response.headers['set-cookie'],
      'refresh_token',
    );
    if (accessToken == null ||
        accessToken.isEmpty ||
        rotatedRefreshToken == null) {
      throw const FormatException(
        'Máy chủ trả về thông tin làm mới phiên không hợp lệ.',
      );
    }

    await _secureStorage.write(key: _keyAccessToken, value: accessToken);
    await _secureStorage.write(
      key: _keyRefreshToken,
      value: rotatedRefreshToken,
    );
    return accessToken;
  }

  Future<AuthResponse> logout() async {
    try {
      final refreshToken = await getRefreshToken();
      final headers = <String, String>{};
      if (refreshToken != null && refreshToken.isNotEmpty) {
        headers['Cookie'] = 'refresh_token=$refreshToken';
      }

      final uri = Uri.parse('${ApiConfig.baseUrl}/auth/logout');
      final request = _httpClient == null
          ? http.post(uri, headers: headers)
          : _httpClient.post(uri, headers: headers);
      final response = await request.timeout(ApiConfig.connectTimeout);
      final decoded = response.body.isNotEmpty
          ? jsonDecode(response.body)
          : null;
      final rootMap = decoded is Map<String, dynamic> ? decoded : null;
      final apiSuccess = rootMap?['success'] is bool
          ? rootMap!['success'] as bool
          : response.statusCode >= 200 && response.statusCode < 300;

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          apiSuccess) {
        return AuthResponse(
          success: true,
          message: rootMap?['message']?.toString() ?? 'Đăng xuất thành công.',
        );
      }

      return AuthResponse(
        success: false,
        message:
            rootMap?['message']?.toString() ??
            'Không thể xác nhận đăng xuất với máy chủ.',
      );
    } on SocketException {
      return const AuthResponse(
        success: false,
        message: 'Không thể kết nối máy chủ để xác nhận đăng xuất.',
      );
    } on http.ClientException {
      return const AuthResponse(
        success: false,
        message: 'Không thể kết nối máy chủ để xác nhận đăng xuất.',
      );
    } on TimeoutException {
      return const AuthResponse(
        success: false,
        message: 'Máy chủ phản hồi quá lâu khi đăng xuất.',
      );
    } on FormatException {
      return const AuthResponse(
        success: false,
        message: 'Máy chủ trả về dữ liệu đăng xuất không hợp lệ.',
      );
    } finally {
      await _secureStorage.delete(key: _keyAccessToken);
      await _secureStorage.delete(key: _keyRefreshToken);
      final prefs = await AppPreferences.getInstance();
      await prefs.clearSession();
    }
  }

  Future<AuthResponse> register(
    String email,
    String password,
    String fullName,
    String phone,
  ) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/auth/register');
      final headers = {'Content-Type': 'application/json'};
      final body = jsonEncode({
        'email': email.trim(),
        'fullName': fullName.trim(),
        'phone': phone.trim(),
        'password': password,
      });
      final request = _httpClient == null
          ? http.post(uri, headers: headers, body: body)
          : _httpClient.post(uri, headers: headers, body: body);
      final res = await request.timeout(ApiConfig.connectTimeout);

      final Object? decoded;
      try {
        decoded = res.body.isNotEmpty ? jsonDecode(res.body) : null;
      } on FormatException {
        return AuthResponse(
          success: false,
          message: res.statusCode >= 200 && res.statusCode < 300
              ? 'Máy chủ trả về dữ liệu không hợp lệ.'
              : 'Đăng ký thất bại (HTTP ${res.statusCode}).',
        );
      }

      final rootMap = decoded is Map<String, dynamic> ? decoded : null;
      final apiSuccess = rootMap?['success'] is bool
          ? rootMap!['success'] as bool
          : res.statusCode >= 200 && res.statusCode < 300;

      if (res.statusCode >= 200 && res.statusCode < 300 && apiSuccess) {
        return AuthResponse(
          success: true,
          message: rootMap?['message']?.toString() ?? 'Đăng ký thành công.',
          role: null,
        );
      }

      return AuthResponse(
        success: false,
        message:
            rootMap?['message']?.toString() ??
            (res.body.isNotEmpty
                ? res.body
                : 'Đăng ký thất bại (HTTP ${res.statusCode}).'),
      );
    } on SocketException {
      return const AuthResponse(
        success: false,
        message: 'Không thể kết nối máy chủ. Vui lòng kiểm tra mạng.',
      );
    } on http.ClientException {
      return const AuthResponse(
        success: false,
        message: 'Không thể kết nối máy chủ. Vui lòng kiểm tra mạng.',
      );
    } on TimeoutException {
      return const AuthResponse(
        success: false,
        message: 'Máy chủ phản hồi quá lâu. Vui lòng thử lại.',
      );
    }
  }
}
