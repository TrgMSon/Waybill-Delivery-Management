import 'package:flutter/material.dart';

import 'home_colors.dart';

class ActiveDeliveryCard extends StatelessWidget {
  const ActiveDeliveryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A172B4D),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'WB-20261201-0842',
                  style: TextStyle(
                    color: HomeColors.navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3DF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Đang giao',
                  style: TextStyle(
                    color: Color(0xFFC17A12),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const _DeliveryStop(
            icon: Icons.radio_button_checked,
            iconColor: HomeColors.blue,
            title: 'Kho vận Bình Thạnh',
            subtitle: '12 Nguyễn Gia Trí, Bình Thạnh',
          ),
          Padding(
            padding: const EdgeInsets.only(left: 9),
            child: Container(
              height: 20,
              width: 1,
              color: const Color(0xFFDDE3EC),
            ),
          ),
          const _DeliveryStop(
            icon: Icons.location_on,
            iconColor: Color(0xFFFF6B6B),
            title: 'Nguyễn Hoàng Nam',
            subtitle: '58 Điện Biên Phủ, Quận 1',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                color: HomeColors.muted,
                size: 17,
              ),
              const SizedBox(width: 7),
              const Text(
                '3 kiện hàng',
                style: TextStyle(color: HomeColors.muted, fontSize: 12),
              ),
              const Spacer(),
              const Icon(
                Icons.payments_outlined,
                color: HomeColors.muted,
                size: 17,
              ),
              const SizedBox(width: 6),
              const Text(
                '45.000đ',
                style: TextStyle(
                  color: HomeColors.navy,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DeliveryStop extends StatelessWidget {
  const _DeliveryStop({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: HomeColors.navy,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(color: HomeColors.muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
