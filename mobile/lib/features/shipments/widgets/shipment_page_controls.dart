import 'package:flutter/material.dart';

import 'package:mobile/features/home/widgets/home_colors.dart';

class ShipmentPageControls extends StatelessWidget {
  const ShipmentPageControls({
    required this.page,
    required this.totalPages,
    required this.totalElements,
    required this.loading,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final int page;
  final int totalPages;
  final int totalElements;
  final bool loading;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final visiblePageCount = totalPages == 0 ? 1 : totalPages;
    return Row(
      children: [
        Expanded(
          child: Text(
            totalElements == 0
                ? 'Không có kết quả'
                : 'Trang ${page + 1} / $visiblePageCount · $totalElements đơn',
            style: const TextStyle(color: HomeColors.muted, fontSize: 11),
          ),
        ),
        IconButton(
          onPressed: loading || page <= 0 ? null : onPrevious,
          tooltip: 'Trang trước',
          icon: const Icon(Icons.chevron_left),
        ),
        IconButton(
          onPressed: loading || page + 1 >= totalPages ? null : onNext,
          tooltip: 'Trang sau',
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
