import 'package:flutter/material.dart';

import 'home_colors.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    required this.email,
    required this.onRefresh,
    required this.onProfileTap,
    required this.refreshing,
    super.key,
  });

  final String? email;
  final VoidCallback onRefresh;
  final VoidCallback onProfileTap;
  final bool refreshing;

  @override
  Widget build(BuildContext context) {
    final displayEmail = email;
    final subtitle = displayEmail == null || displayEmail.isEmpty
        ? 'Chào mừng trở lại'
        : displayEmail;
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFE2EBFF),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.person, color: HomeColors.blue, size: 27),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Xin chào, tài xế',
                style: TextStyle(color: HomeColors.muted, fontSize: 13),
              ),
              SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: HomeColors.navy,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onProfileTap,
          tooltip: 'Hồ sơ',
          icon: const Icon(
            Icons.account_circle_outlined,
            color: HomeColors.navy,
          ),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            minimumSize: const Size(44, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: refreshing ? null : onRefresh,
          tooltip: 'Tải lại',
          icon: refreshing
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh, color: HomeColors.navy),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            minimumSize: const Size(44, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ),
      ],
    );
  }
}
