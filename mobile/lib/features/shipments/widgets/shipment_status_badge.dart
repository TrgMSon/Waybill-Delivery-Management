import 'package:flutter/material.dart';

class ShipmentStatusBadge extends StatelessWidget {
  const ShipmentStatusBadge({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, foreground, background) = switch (status) {
      'CREATED' => (
        'Mới tạo',
        const Color(0xFF536274),
        const Color(0xFFF0F2F5),
      ),
      'ASSIGNED' => (
        'Đã phân công',
        const Color(0xFFC17A12),
        const Color(0xFFFFF3DF),
      ),
      'PICKED_UP' => (
        'Đã lấy hàng',
        const Color(0xFF246B64),
        const Color(0xFFE7F7EF),
      ),
      'IN_TRANSIT' => (
        'Đang vận chuyển',
        const Color(0xFF246B64),
        const Color(0xFFE7F7EF),
      ),
      'DELIVERED' => (
        'Đã giao thành công',
        const Color(0xFF1E8054),
        const Color(0xFFE5F6ED),
      ),
      'DELIVERY_FAILED' => (
        'Giao thất bại',
        const Color(0xFFC64747),
        const Color(0xFFFFEEEE),
      ),
      'RETURNING' => (
        'Đang hoàn hàng',
        const Color(0xFF7651A8),
        const Color(0xFFF2ECFA),
      ),
      'RETURNED' => (
        'Đã hoàn hàng',
        const Color(0xFF536274),
        const Color(0xFFF0F2F5),
      ),
      'CANCELLED' => (
        'Đã hủy',
        const Color(0xFFC64747),
        const Color(0xFFFFEEEE),
      ),
      _ => (status, const Color(0xFF536274), const Color(0xFFF0F2F5)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
