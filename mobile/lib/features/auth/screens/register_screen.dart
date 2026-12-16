import 'package:flutter/material.dart';
import 'package:mobile/features/auth/models/auth_response.dart';
import 'package:mobile/features/auth/service/auth_service.dart';
import 'package:mobile/features/auth/widgets/register_form.dart';
import 'package:mobile/features/auth/widgets/register_intro.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({this.authService, super.key});

  final AuthService? authService;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();
  bool _isSubmitting = false;
  String? _errorMessage;

  Future<void> _register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final AuthResponse response;
    try {
      response = await _authService.register(email, password, fullName, phone);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString();
        _isSubmitting = false;
      });
      return;
    }

    if (!mounted) return;
    if (response.success) {
      Navigator.of(context).pop(response.message);
      return;
    }

    setState(() {
      _errorMessage = response.message;
      _isSubmitting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F6FA),
        foregroundColor: const Color(0xFF172B4D),
        elevation: 0,
        title: const Text(
          'Đăng ký',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                24,
                12,
                24,
                24 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  children: [
                    const RegisterIntro(),
                    const SizedBox(height: 28),
                    RegisterForm(
                      isSubmitting: _isSubmitting,
                      errorMessage: _errorMessage,
                      onSubmit: _register,
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text('Đã có tài khoản? Đăng nhập'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
