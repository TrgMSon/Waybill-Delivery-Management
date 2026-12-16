import 'package:flutter/material.dart';
import 'package:mobile/features/home/widgets/home_colors.dart';
import 'package:mobile/features/shipments/models/driver_shipment.dart';
import 'package:mobile/features/shipments/widgets/shipment_status_badge.dart';

class ShipmentCard extends StatelessWidget {
  const ShipmentCard({required this.shipment, required this.onTap, super.key});

  final DriverShipment shipment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                  ShipmentStatusBadge(status: shipment.status),
                ],
              ),
              const SizedBox(height: 14),
              _ShipmentCardInfo(
                icon: Icons.person_outline,
                title: shipment.receiverName,
                subtitle: shipment.receiverPhone,
              ),
              const SizedBox(height: 10),
              _ShipmentCardInfo(
                icon: Icons.location_on_outlined,
                title: shipment.deliveryAddress,
              ),
              if (shipment.codAmount != null ||
                  shipment.shippingFee != null) ...[
                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFFECEFF4)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (shipment.codAmount != null)
                      _AmountInfo(label: 'COD', amount: shipment.codAmount!),
                    if (shipment.codAmount != null &&
                        shipment.shippingFee != null)
                      const SizedBox(width: 20),
                    if (shipment.shippingFee != null)
                      _AmountInfo(
                        label: 'Phí giao',
                        amount: shipment.shippingFee!,
                      ),
                    const Spacer(),
                    const Icon(
                      Icons.chevron_right,
                      color: HomeColors.muted,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ShipmentCardInfo extends StatelessWidget {
  const _ShipmentCardInfo({
    required this.icon,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: HomeColors.muted, size: 17),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: HomeColors.navy,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(
                  subtitle!,
                  style: const TextStyle(color: HomeColors.muted, fontSize: 11),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _AmountInfo extends StatelessWidget {
  const _AmountInfo({required this.label, required this.amount});

  final String label;
  final num amount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: HomeColors.muted, fontSize: 10),
        ),
        const SizedBox(height: 3),
        Text(
          '${_formatAmount(amount)}đ',
          style: const TextStyle(
            color: HomeColors.navy,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  String _formatAmount(num amount) {
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]}.',
        );
  }
}
