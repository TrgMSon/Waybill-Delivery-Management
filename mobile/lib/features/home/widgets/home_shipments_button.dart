import 'package:flutter/material.dart';

import 'home_colors.dart';

class HomeShipmentsButton extends StatelessWidget {
  const HomeShipmentsButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.receipt_long_outlined, size: 19),
        label: const Text('Xem danh sách đơn hàng'),
        style: OutlinedButton.styleFrom(
          foregroundColor: HomeColors.blue,
          backgroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          side: const BorderSide(color: Color(0xFFDCE6FF)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
