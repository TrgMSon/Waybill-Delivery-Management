import 'package:flutter/material.dart';

import 'auth_text_form_field.dart';

class RegisterForm extends StatefulWidget {
  const RegisterForm({
    required this.isSubmitting,
    required this.errorMessage,
    required this.onSubmit,
    super.key,
  });

  final bool isSubmitting;
  final String? errorMessage;
  final Future<void> Function({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  })
  onSubmit;

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (widget.isSubmitting || !_formKey.currentState!.validate()) return;

    await widget.onSubmit(
      fullName: _fullNameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      phone: _phoneController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTextFormField(
            controller: _fullNameController,
            label: 'Họ và tên',
            hint: 'Nguyễn Văn A',
            icon: Icons.person_outline_rounded,
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.next,
            maxLength: 150,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Vui lòng nhập họ và tên.';
              }
              if (value.trim().length > 150) {
                return 'Họ và tên tối đa 150 ký tự.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          AuthTextFormField(
            controller: _emailController,
            label: 'Email',
            hint: 'ten@email.com',
            icon: Icons.alternate_email_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: (value) {
              final email = value?.trim() ?? '';
              if (email.isEmpty) return 'Vui lòng nhập email.';
              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                return 'Email không đúng định dạng.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          AuthTextFormField(
            controller: _phoneController,
            label: 'Số điện thoại (không bắt buộc)',
            hint: '0901234567',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            maxLength: 20,
            validator: (value) {
              if ((value?.trim().length ?? 0) > 20) {
                return 'Số điện thoại tối đa 20 ký tự.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          AuthTextFormField(
            controller: _passwordController,
            label: 'Mật khẩu',
            hint: 'Ít nhất 8 ký tự',
            icon: Icons.lock_outline_rounded,
            textInputAction: TextInputAction.next,
            obscureText: _obscurePassword,
            suffix: IconButton(
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
              tooltip: _obscurePassword ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: const Color(0xFF8793A5),
                size: 21,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng nhập mật khẩu.';
              }
              if (value.length < 8) {
                return 'Mật khẩu phải có ít nhất 8 ký tự.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          AuthTextFormField(
            controller: _confirmPasswordController,
            label: 'Xác nhận mật khẩu',
            hint: 'Nhập lại mật khẩu',
            icon: Icons.lock_reset_outlined,
            textInputAction: TextInputAction.done,
            obscureText: _obscureConfirmation,
            suffix: IconButton(
              onPressed: () {
                setState(() => _obscureConfirmation = !_obscureConfirmation);
              },
              tooltip: _obscureConfirmation ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
              icon: Icon(
                _obscureConfirmation
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: const Color(0xFF8793A5),
                size: 21,
              ),
            ),
            onFieldSubmitted: (_) => _submit(),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng xác nhận mật khẩu.';
              }
              if (value != _passwordController.text) {
                return 'Mật khẩu xác nhận không khớp.';
              }
              return null;
            },
          ),
          if (widget.errorMessage != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEEEE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                widget.errorMessage!,
                style: const TextStyle(color: Color(0xFF9C3434), fontSize: 12),
              ),
            ),
          ],
          const SizedBox(height: 22),
          SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: widget.isSubmitting ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF246BFD),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              child: widget.isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Tạo tài khoản'),
            ),
          ),
        ],
      ),
    );
  }
}
