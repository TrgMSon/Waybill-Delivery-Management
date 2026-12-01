import 'package:flutter/material.dart';

import 'home_colors.dart';

class TodayStats extends StatelessWidget {
  const TodayStats({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: _StatCard(
            icon: Icons.inventory_2_outlined,
            label: 'Đơn đã giao',
            value: '12',
            accent: HomeColors.blue,
            iconBackground: Color(0xFFEAF0FF),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: _StatCard(
            icon: Icons.account_balance_wallet_outlined,
            label: 'Thu nhập',
            value: '850K',
            accent: Color(0xFF1E9B62),
            iconBackground: Color(0xFFE7F7EF),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    required this.iconBackground,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final Color iconBackground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(height: 13),
          Text(
            label,
            style: const TextStyle(color: HomeColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: HomeColors.navy,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
