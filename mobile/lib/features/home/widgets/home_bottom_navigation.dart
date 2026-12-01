import 'package:flutter/material.dart';

import 'home_colors.dart';

class HomeBottomNavigation extends StatelessWidget {
  const HomeBottomNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFECEFF4))),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _BottomNavigationItem(
            icon: Icons.home_rounded,
            label: 'Trang chủ',
            selected: true,
          ),
          _BottomNavigationItem(
            icon: Icons.receipt_long_outlined,
            label: 'Đơn hàng',
          ),
          _BottomNavigationItem(
            icon: Icons.account_balance_wallet_outlined,
            label: 'Thu nhập',
          ),
          _BottomNavigationItem(icon: Icons.person_outline, label: 'Tài khoản'),
        ],
      ),
    );
  }
}

class _BottomNavigationItem extends StatelessWidget {
  const _BottomNavigationItem({
    required this.icon,
    required this.label,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected ? HomeColors.blue : HomeColors.muted;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
