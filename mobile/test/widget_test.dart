import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/home/models/driver_home_assignment.dart';
import 'package:mobile/features/home/screens/home_screen.dart';
import 'package:mobile/features/home/services/driver_home_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'user': '{"email":"driver@example.com"}',
    });
  });

  testWidgets('shows assignments returned by the home data source', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(repository: _FakeDriverHomeRepository())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lời mời giao hàng'), findsOneWidget);
    expect(find.text('TMS261206ABC123'), findsOneWidget);
    expect(find.text('Chờ xác nhận'), findsOneWidget);
    expect(find.text('Đơn đang thực hiện'), findsOneWidget);
    expect(find.text('TMS261206XYZ789'), findsOneWidget);
    expect(find.text('Đang vận chuyển'), findsOneWidget);
    expect(find.text('58 Điện Biên Phủ, Quận 1'), findsNWidgets(2));
    expect(find.text('30.000đ'), findsNWidgets(2));
    expect(find.text('850K'), findsNothing);
    expect(find.text('Lộ trình tiếp theo'), findsNothing);
  });
}

class _FakeDriverHomeRepository implements DriverHomeRepository {
  @override
  Future<DriverHomeData> loadHomeData() async {
    return DriverHomeData(
      offeredAssignments: [
        DriverHomeAssignment(
          id: 1,
          status: 'OFFERED',
          shipment: _shipment(
            id: 11,
            trackingCode: 'TMS261206ABC123',
            status: 'ASSIGNED',
          ),
        ),
      ],
      acceptedAssignments: [
        DriverHomeAssignment(
          id: 2,
          status: 'ACCEPTED',
          shipment: _shipment(
            id: 12,
            trackingCode: 'TMS261206XYZ789',
            status: 'IN_TRANSIT',
          ),
        ),
      ],
    );
  }

  DriverHomeShipment _shipment({
    required int id,
    required String trackingCode,
    required String status,
  }) {
    return DriverHomeShipment(
      id: id,
      trackingCode: trackingCode,
      receiverName: 'Nguyễn Hoàng Nam',
      receiverPhone: '0900000000',
      deliveryAddress: '58 Điện Biên Phủ, Quận 1',
      status: status,
      codAmount: 30000,
    );
  }
}
