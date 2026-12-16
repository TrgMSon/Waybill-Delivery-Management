import 'package:flutter/material.dart';
import 'package:mobile/features/home/widgets/home_colors.dart';
import 'package:mobile/features/home/widgets/home_error_message.dart';
import 'package:mobile/features/home/widgets/home_loading_indicator.dart';
import 'package:mobile/features/shipments/models/driver_shipment.dart';
import 'package:mobile/features/shipments/services/driver_shipment_service.dart';
import 'package:mobile/features/shipments/widgets/shipment_detail_section.dart';
import 'package:mobile/features/shipments/widgets/shipment_status_badge.dart';

class ShipmentDetailScreen extends StatefulWidget {
  const ShipmentDetailScreen({
    required this.shipmentId,
    this.repository,
    super.key,
  });

  final int shipmentId;
  final DriverShipmentRepository? repository;

  @override
  State<ShipmentDetailScreen> createState() => _ShipmentDetailScreenState();
}

class _ShipmentDetailScreenState extends State<ShipmentDetailScreen> {
  late final DriverShipmentRepository _repository =
      widget.repository ?? DriverShipmentService();
  DriverShipment? _shipment;
  String? _errorMessage;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadShipment();
  }

  Future<void> _loadShipment() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final shipment = await _repository.getShipment(widget.shipmentId);
      if (!mounted) return;
      setState(() {
        _shipment = shipment;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final shipment = _shipment;

    return Scaffold(
      backgroundColor: HomeColors.canvas,
      appBar: AppBar(
        title: const Text('Chi tiết vận đơn'),
        backgroundColor: HomeColors.canvas,
        foregroundColor: HomeColors.navy,
        surfaceTintColor: Colors.transparent,
      ),
      body: _isLoading && shipment == null
          ? const HomeLoadingIndicator()
          : shipment == null
          ? _buildError()
          : RefreshIndicator(
              onRefresh: _loadShipment,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  _ShipmentDetailHeader(shipment: shipment),
                  const SizedBox(height: 16),
                  ShipmentDetailSection(
                    title: 'Thông tin lấy hàng',
                    icon: Icons.storefront_outlined,
                    children: [
                      ShipmentDetailRow(
                        label: 'Người gửi',
                        value: shipment.senderName,
                      ),
                      ShipmentDetailRow(
                        label: 'Điện thoại',
                        value: shipment.senderPhone,
                      ),
                      ShipmentDetailRow(
                        label: 'Địa chỉ lấy',
                        value: shipment.pickupAddress,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ShipmentDetailSection(
                    title: 'Thông tin giao hàng',
                    icon: Icons.location_on_outlined,
                    children: [
                      ShipmentDetailRow(
                        label: 'Người nhận',
                        value: shipment.receiverName,
                      ),
                      ShipmentDetailRow(
                        label: 'Điện thoại',
                        value: shipment.receiverPhone,
                      ),
                      ShipmentDetailRow(
                        label: 'Địa chỉ giao',
                        value: shipment.deliveryAddress,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ShipmentDetailSection(
                    title: 'Thông tin vận đơn',
                    icon: Icons.inventory_2_outlined,
                    children: [
                      if (shipment.weightKg != null)
                        ShipmentDetailRow(
                          label: 'Khối lượng',
                          value: '${shipment.weightKg} kg',
                        ),
                      if (shipment.codAmount != null)
                        ShipmentDetailRow(
                          label: 'COD thu hộ',
                          value: '${_formatAmount(shipment.codAmount!)}đ',
                          emphasized: true,
                        ),
                      if (shipment.shippingFee != null)
                        ShipmentDetailRow(
                          label: 'Phí vận chuyển',
                          value: '${_formatAmount(shipment.shippingFee!)}đ',
                        ),
                      if (shipment.createdAt != null)
                        ShipmentDetailRow(
                          label: 'Ngày tạo',
                          value: _formatDate(shipment.createdAt!),
                        ),
                      if (shipment.deliveredAt != null)
                        ShipmentDetailRow(
                          label: 'Ngày giao',
                          value: _formatDate(shipment.deliveredAt!),
                        ),
                      if (shipment.note?.trim().isNotEmpty == true)
                        ShipmentDetailRow(
                          label: 'Ghi chú',
                          value: shipment.note!,
                        ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: HomeErrorMessage(
          message: _errorMessage ?? 'Không thể tải chi tiết vận đơn.',
          onRetry: _loadShipment,
          isLoading: _isLoading,
        ),
      ),
    );
  }

  String _formatDate(DateTime value) {
    final local = value.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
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

class _ShipmentDetailHeader extends StatelessWidget {
  const _ShipmentDetailHeader({required this.shipment});

  final DriverShipment shipment;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF0FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: HomeColors.blue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shipment.trackingCode,
                  style: const TextStyle(
                    color: HomeColors.navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                ShipmentStatusBadge(status: shipment.status),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
