import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/shipments/models/driver_shipment.dart';
import 'package:mobile/features/shipments/screens/shipment_list_screen.dart';
import 'package:mobile/features/shipments/services/driver_shipment_service.dart';

void main() {
  testWidgets('filters shipments and opens details', (tester) async {
    final repository = _FakeShipmentRepository();
    await tester.pumpWidget(
      MaterialApp(home: ShipmentListScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Đơn hàng của tôi'), findsOneWidget);
    expect(find.text('TMS261216ABC123'), findsOneWidget);

    await tester.tap(find.text('Tất cả trạng thái'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đang vận chuyển').last);
    await tester.pumpAndSettle();

    expect(repository.requestedStatuses, [null, 'IN_TRANSIT']);

    await tester.tap(find.byTooltip('Trang sau'));
    await tester.pumpAndSettle();
    expect(repository.requestedPages, [0, 0, 1]);

    await tester.tap(find.text('TMS261216ABC123'));
    await tester.pumpAndSettle();

    expect(repository.requestedDetails, [42]);
    expect(find.text('Chi tiết vận đơn'), findsOneWidget);
    expect(find.text('Thông tin lấy hàng'), findsOneWidget);
    expect(find.text('Kho PTIT'), findsOneWidget);
    expect(find.text('Thông tin giao hàng'), findsOneWidget);
    expect(find.text('Lê Minh'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Khối lượng'), findsOneWidget);
    expect(find.text('1.5 kg'), findsOneWidget);
    expect(find.text('125.000đ'), findsOneWidget);
  });

  testWidgets('shows an empty state when no shipments match', (tester) async {
    final repository = _FakeShipmentRepository(empty: true);
    await tester.pumpWidget(
      MaterialApp(home: ShipmentListScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Không có vận đơn'), findsOneWidget);
    expect(find.text('TMS261216ABC123'), findsNothing);
  });
}

class _FakeShipmentRepository implements DriverShipmentRepository {
  _FakeShipmentRepository({this.empty = false});

  final bool empty;
  final requestedStatuses = <String?>[];
  final requestedPages = <int>[];
  final requestedDetails = <int>[];

  @override
  Future<DriverShipmentPage> getShipments({
    required int page,
    required String? status,
  }) async {
    requestedPages.add(page);
    requestedStatuses.add(status);
    return DriverShipmentPage(
      content: empty ? [] : [_shipment()],
      page: page,
      totalPages: 2,
      totalElements: empty ? 0 : 11,
    );
  }

  @override
  Future<DriverShipment> getShipment(int shipmentId) async {
    requestedDetails.add(shipmentId);
    return _shipment();
  }

  DriverShipment _shipment() {
    return const DriverShipment(
      id: 42,
      trackingCode: 'TMS261216ABC123',
      senderName: 'Kho PTIT',
      senderPhone: '0901000000',
      pickupAddress: 'Đường Trịnh Văn Bô, Nam Từ Liêm',
      receiverName: 'Lê Minh',
      receiverPhone: '0902000000',
      deliveryAddress: 'Cầu Giấy, Hà Nội',
      status: 'IN_TRANSIT',
      createdAt: null,
      weightKg: 1.5,
      codAmount: 125000,
      shippingFee: 25000,
      note: 'Gọi trước khi giao',
    );
  }
}
