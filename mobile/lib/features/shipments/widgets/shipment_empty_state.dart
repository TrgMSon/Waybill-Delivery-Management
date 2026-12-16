import 'package:flutter/material.dart';

import 'package:mobile/features/home/widgets/home_colors.dart';

class ShipmentEmptyState extends StatelessWidget {
  const ShipmentEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Icon(Icons.inventory_2_outlined, color: HomeColors.muted, size: 34),
          SizedBox(height: 10),
          Text(
            'Không có vận đơn',
            style: TextStyle(
              color: HomeColors.navy,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Vận đơn được phân công cho bạn sẽ hiển thị tại đây.',
            textAlign: TextAlign.center,
            style: TextStyle(color: HomeColors.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
