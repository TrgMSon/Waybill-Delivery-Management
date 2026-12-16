import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/models/auth_response.dart';
import 'package:mobile/features/auth/screens/profile_screen.dart';
import 'package:mobile/utils/app_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'user': '{"id":7,"email":"driver@example.com","fullName":"Nguyễn Văn An","role":"DRIVER"}',
    });
  });

  testWidgets('shows cached driver details and confirms logout', (
    tester,
  ) async {
    final preferences = await AppPreferences.getInstance();
    await preferences.setUserJson(
      '{"id":7,"email":"driver@example.com","fullName":"Nguyễn Văn An","role":"DRIVER"}',
    );
    var logoutCalled = false;

    await tester.pumpWidget(
      MaterialApp(
        routes: {
          '/login': (_) => const Scaffold(body: Text('Màn hình đăng nhập')),
        },
        home: ProfileScreen(
          logout: () async {
            logoutCalled = true;
            return const AuthResponse(
              success: true,
              message: 'Đăng xuất thành công.',
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hồ sơ tài xế'), findsOneWidget);
    expect(find.text('Nguyễn Văn An'), findsNWidgets(2));
    expect(find.text('driver@example.com'), findsNWidgets(2));
    expect(find.text('Mã tài khoản'), findsOneWidget);
    expect(find.text('Tài xế'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Đăng xuất'));
    await tester.pumpAndSettle();
    expect(
      find.text('Bạn có chắc chắn muốn đăng xuất khỏi tài khoản?'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Đăng xuất'));
    await tester.pumpAndSettle();

    expect(logoutCalled, isTrue);
    expect(find.text('Màn hình đăng nhập'), findsOneWidget);
    expect(find.text('Đăng xuất thành công.'), findsOneWidget);
  });
}
