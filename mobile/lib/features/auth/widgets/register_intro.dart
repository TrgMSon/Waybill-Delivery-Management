import 'package:flutter/material.dart';

class RegisterIntro extends StatelessWidget {
  const RegisterIntro({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 76,
          height: 76,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x140F172A),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
        ),
        const SizedBox(height: 22),
        const Text(
          'Tạo tài khoản tài xế',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF172B4D),
            fontSize: 25,
            height: 1.2,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Đăng ký để bắt đầu nhận và giao đơn hàng.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF7C8798), fontSize: 13),
        ),
      ],
    );
  }
}
