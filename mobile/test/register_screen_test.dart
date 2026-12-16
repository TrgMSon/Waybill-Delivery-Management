import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/features/auth/screens/login_screen.dart';
import 'package:mobile/features/auth/screens/register_screen.dart';
import 'package:mobile/features/auth/service/auth_service.dart';

void main() {
  testWidgets('login opens register and returns without a route type error', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.ensureVisible(find.text('Chưa có tài khoản? Đăng ký tài xế'));
    await tester.tap(find.text('Chưa có tài khoản? Đăng ký tài xế'));
    await tester.pumpAndSettle();

    expect(find.text('Tạo tài khoản tài xế'), findsOneWidget);

    final loginLink = find.text('Đã có tài khoản? Đăng nhập');
    await tester.ensureVisible(loginLink);
    await tester.tap(loginLink);
    await tester.pumpAndSettle();

    expect(find.text('Chào mừng trở lại'), findsOneWidget);
  });

  testWidgets('validates form and registers with the backend contract', (
    tester,
  ) async {
    http.Request? capturedRequest;
    final service = AuthService(
      client: MockClient((request) async {
        capturedRequest = request;
        return http.Response(
          jsonEncode({
            'success': true,
            'statusCode': 201,
            'message': 'Đăng ký tài khoản thành công!',
            'data': null,
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    String? returnedMessage;
    final navigatorKey = GlobalKey<NavigatorState>();

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        home: Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () async {
                returnedMessage = await navigatorKey.currentState!.push<String>(
                  MaterialPageRoute(
                    builder: (_) => RegisterScreen(authService: service),
                  ),
                );
              },
              child: const Text('Mở đăng ký'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở đăng ký'));
    await tester.pumpAndSettle();
    final submitButton = find.widgetWithText(FilledButton, 'Tạo tài khoản');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();
    expect(find.text('Vui lòng nhập họ và tên.'), findsOneWidget);
    expect(capturedRequest, isNull);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '  Nguyễn Văn A  ');
    await tester.enterText(fields.at(1), '  driver@example.com ');
    await tester.enterText(fields.at(2), '0901234567');
    await tester.enterText(fields.at(3), 'password123');
    await tester.enterText(fields.at(4), 'password123');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(capturedRequest, isNotNull);
    expect(capturedRequest!.method, 'POST');
    expect(capturedRequest!.url.path, '/api/auth/register');
    expect(jsonDecode(capturedRequest!.body), {
      'email': 'driver@example.com',
      'fullName': 'Nguyễn Văn A',
      'phone': '0901234567',
      'password': 'password123',
    });
    expect(returnedMessage, 'Đăng ký tài khoản thành công!');
  });

  testWidgets('shows backend registration errors without leaving the form', (
    tester,
  ) async {
    final service = AuthService(
      client: MockClient((_) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'statusCode': 409,
            'message': 'Email này đã được đăng ký.',
          }),
          409,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    await tester.pumpWidget(
      MaterialApp(home: RegisterScreen(authService: service)),
    );
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Nguyễn Văn A');
    await tester.enterText(fields.at(1), 'driver@example.com');
    await tester.enterText(fields.at(3), 'password123');
    await tester.enterText(fields.at(4), 'password123');
    final submitButton = find.widgetWithText(FilledButton, 'Tạo tài khoản');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text('Email này đã được đăng ký.'), findsOneWidget);
    expect(find.text('Tạo tài khoản tài xế'), findsOneWidget);
  });
}
