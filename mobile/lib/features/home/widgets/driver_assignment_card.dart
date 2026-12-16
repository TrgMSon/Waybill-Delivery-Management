import 'package:flutter/material.dart';

import '../models/driver_home_assignment.dart';
import 'home_colors.dart';

class DriverAssignmentCard extends StatelessWidget {
  const DriverAssignmentCard({
    required this.assignment,
    required this.isOffer,
    required this.actionsDisabled,
    required this.isSubmitting,
    required this.onAccept,
    required this.onReject,
    super.key,
  });

  final DriverHomeAssignment assignment;
  final bool isOffer;
  final bool actionsDisabled;
  final bool isSubmitting;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final shipment = assignment.shipment;
    final statusLabel = isOffer
        ? 'Chờ xác nhận'
        : _shipmentStatusLabel(shipment.status);
    final (statusColor, statusBackground) = switch (shipment.status) {
      'DELIVERY_FAILED' => (const Color(0xFFC64747), const Color(0xFFFFEEEE)),
      'IN_TRANSIT' ||
      'PICKED_UP' => (const Color(0xFF246B64), const Color(0xFFE7F7EF)),
      _ when isOffer => (const Color(0xFFC17A12), const Color(0xFFFFF3DF)),
      _ => (const Color(0xFF246B64), const Color(0xFFE7F7EF)),
    };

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
              Expanded(
                child: Text(
                  shipment.trackingCode,
                  style: const TextStyle(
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
                  color: statusBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            shipment.receiverName,
            style: const TextStyle(
              color: HomeColors.navy,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            shipment.receiverPhone,
            style: const TextStyle(color: HomeColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: HomeColors.blue,
                size: 17,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  shipment.deliveryAddress,
                  style: const TextStyle(
                    color: HomeColors.navy,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          if (shipment.codAmount != null) ...[
            const SizedBox(height: 14),
            const Divider(height: 1, color: Color(0xFFECEFF4)),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.payments_outlined,
                  color: HomeColors.muted,
                  size: 17,
                ),
                const SizedBox(width: 7),
                const Text(
                  'COD thu hộ',
                  style: TextStyle(color: HomeColors.muted, fontSize: 12),
                ),
                const Spacer(),
                Text(
                  '${_formatAmount(shipment.codAmount!)}đ',
                  style: const TextStyle(
                    color: HomeColors.navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
          if (isOffer) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: actionsDisabled ? null : onReject,
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text('Từ chối'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFC64747),
                      side: const BorderSide(color: Color(0xFFF0CACA)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: actionsDisabled ? null : onAccept,
                    icon: isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_rounded, size: 18),
                    label: Text(isSubmitting ? 'Đang gửi' : 'Chấp nhận'),
                    style: FilledButton.styleFrom(
                      backgroundColor: HomeColors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _shipmentStatusLabel(String status) {
    return switch (status) {
      'ASSIGNED' => 'Đã phân công',
      'PICKED_UP' => 'Đã lấy hàng',
      'IN_TRANSIT' => 'Đang vận chuyển',
      'DELIVERY_FAILED' => 'Giao thất bại',
      _ => status,
    };
  }

  String _formatAmount(num amount) {
    final digits = amount.toStringAsFixed(0);
    return digits.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
  }
}
