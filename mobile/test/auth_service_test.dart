import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/features/auth/service/auth_service.dart';
import 'package:mobile/utils/app_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'role': 'DRIVER',
      'user': '{"id":7,"email":"driver@example.com"}',
    });
    FlutterSecureStorage.setMockInitialValues({
      'accessToken': 'access-token',
      'refreshToken': 'refresh-token',
    });
  });

  test('logout revokes the refresh token and clears local session', () async {
    http.Request? capturedRequest;
    final service = AuthService(
      client: MockClient((request) async {
        capturedRequest = request;
        return http.Response(
          jsonEncode({
            'success': true,
            'statusCode': 200,
            'message': 'Đăng xuất thành công.',
            'data': null,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final response = await service.logout();

    expect(response.success, isTrue);
    expect(capturedRequest?.method, 'POST');
    expect(capturedRequest?.url.path, '/api/auth/logout');
    expect(capturedRequest?.headers['cookie'], 'refresh_token=refresh-token');
    expect(await service.getAccessToken(), isNull);
    expect(await service.getRefreshToken(), isNull);
    final preferences = await AppPreferences.getInstance();
    expect(preferences.getRole(), isNull);
    expect(preferences.getUserJson(), isNull);
  });
}
