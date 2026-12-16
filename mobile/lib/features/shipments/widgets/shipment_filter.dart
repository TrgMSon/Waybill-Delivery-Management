import 'package:flutter/material.dart';

import 'package:mobile/features/home/widgets/home_colors.dart';

class ShipmentFilter extends StatelessWidget {
  const ShipmentFilter({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String? value;
  final ValueChanged<String?> onChanged;

  static const _statuses = <String, String>{
    '': 'Tất cả trạng thái',
    'ASSIGNED': 'Đã phân công',
    'PICKED_UP': 'Đã lấy hàng',
    'IN_TRANSIT': 'Đang vận chuyển',
    'DELIVERED': 'Đã giao thành công',
    'DELIVERY_FAILED': 'Giao thất bại',
    'RETURNING': 'Đang hoàn hàng',
    'RETURNED': 'Đã hoàn hàng',
    'CANCELLED': 'Đã hủy',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE7EAF0)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value ?? '',
          isExpanded: true,
          icon: const Icon(Icons.expand_more, color: HomeColors.muted),
          style: const TextStyle(
            color: HomeColors.navy,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          items: _statuses.entries
              .map(
                (entry) => DropdownMenuItem(
                  value: entry.key,
                  child: Text(entry.value),
                ),
              )
              .toList(),
          onChanged: (status) =>
              onChanged(status?.isEmpty == true ? null : status),
        ),
      ),
    );
  }
}
