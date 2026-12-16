import 'package:flutter/material.dart';
import 'package:mobile/features/home/widgets/home_colors.dart';
import 'package:mobile/features/home/widgets/home_error_message.dart';
import 'package:mobile/features/home/widgets/home_loading_indicator.dart';
import 'package:mobile/features/shipments/models/driver_shipment.dart';
import 'package:mobile/features/shipments/services/driver_shipment_service.dart';
import 'package:mobile/features/shipments/screens/shipment_detail_screen.dart';
import 'package:mobile/features/shipments/widgets/shipment_card.dart';
import 'package:mobile/features/shipments/widgets/shipment_empty_state.dart';
import 'package:mobile/features/shipments/widgets/shipment_filter.dart';
import 'package:mobile/features/shipments/widgets/shipment_page_controls.dart';

class ShipmentListScreen extends StatefulWidget {
  const ShipmentListScreen({this.repository, super.key});

  final DriverShipmentRepository? repository;

  @override
  State<ShipmentListScreen> createState() => _ShipmentListScreenState();
}

class _ShipmentListScreenState extends State<ShipmentListScreen> {
  late final DriverShipmentRepository _repository =
      widget.repository ?? DriverShipmentService();
  DriverShipmentPage? _shipmentPage;
  String? _selectedStatus;
  String? _errorMessage;
  int _page = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadShipments();
  }

  Future<void> _loadShipments({
    int? page,
    String? status,
    bool updateStatus = false,
  }) async {
    final requestedPage = page ?? _page;
    final requestedStatus = updateStatus ? status : _selectedStatus;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _repository.getShipments(
        page: requestedPage,
        status: requestedStatus,
      );
      if (!mounted) return;
      setState(() {
        _shipmentPage = result;
        _page = requestedPage;
        _selectedStatus = requestedStatus;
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
    final shipmentPage = _shipmentPage;

    return Scaffold(
      backgroundColor: HomeColors.canvas,
      appBar: AppBar(
        title: const Text('Đơn hàng của tôi'),
        backgroundColor: HomeColors.canvas,
        foregroundColor: HomeColors.navy,
        surfaceTintColor: Colors.transparent,
      ),
      body: RefreshIndicator(
        onRefresh: _loadShipments,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          children: [
            ShipmentFilter(
              value: _selectedStatus,
              onChanged: (status) {
                _loadShipments(page: 0, status: status, updateStatus: true);
              },
            ),
            const SizedBox(height: 16),
            if (_errorMessage != null) ...[
              HomeErrorMessage(
                message: _errorMessage!,
                onRetry: _loadShipments,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 16),
            ],
            if (_isLoading && shipmentPage == null)
              const HomeLoadingIndicator()
            else if (shipmentPage != null && shipmentPage.content.isEmpty)
              const ShipmentEmptyState()
            else if (shipmentPage != null)
              ...shipmentPage.content.map(
                (shipment) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ShipmentCard(
                    shipment: shipment,
                    onTap: () => _openShipment(shipment),
                  ),
                ),
              ),
            if (shipmentPage != null && shipmentPage.totalPages > 1)
              ShipmentPageControls(
                page: _page,
                totalPages: shipmentPage.totalPages,
                totalElements: shipmentPage.totalElements,
                loading: _isLoading,
                onPrevious: () => _loadShipments(page: _page - 1),
                onNext: () => _loadShipments(page: _page + 1),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openShipment(DriverShipment shipment) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShipmentDetailScreen(
          shipmentId: shipment.id,
          repository: _repository,
        ),
      ),
    );
  }
}
