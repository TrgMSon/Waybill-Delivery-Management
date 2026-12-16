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

  testWidgets('opens the profile from the home screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(repository: _FakeDriverHomeRepository())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Hồ sơ'));
    await tester.pumpAndSettle();

    expect(find.text('Hồ sơ tài xế'), findsOneWidget);
  });

  testWidgets('accepts an offered assignment', (tester) async {
    final repository = _FakeDriverHomeRepository();
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Chấp nhận'));
    await tester.pumpAndSettle();

    expect(repository.acceptedAssignmentIds, [1]);
    expect(find.text('Đã chấp nhận lời mời giao hàng.'), findsOneWidget);
  });

  testWidgets('requires a reason before rejecting an offered assignment', (
    tester,
  ) async {
    final repository = _FakeDriverHomeRepository();
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(OutlinedButton, 'Từ chối'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xác nhận từ chối'));
    await tester.pumpAndSettle();

    expect(find.text('Vui lòng nhập lý do từ chối.'), findsOneWidget);
    expect(repository.rejectedAssignments, isEmpty);

    await tester.enterText(find.byType(TextFormField), 'Không thể nhận đơn');
    await tester.tap(find.text('Xác nhận từ chối'));
    await tester.pumpAndSettle();

    expect(repository.rejectedAssignments, [
      (assignmentId: 1, shipmentId: 11, reason: 'Không thể nhận đơn'),
    ]);
  });
}

class _FakeDriverHomeRepository implements DriverHomeRepository {
  final List<int> acceptedAssignmentIds = [];
  final List<({int assignmentId, int shipmentId, String reason})>
  rejectedAssignments = [];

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

  @override
  Future<void> acceptAssignment(int assignmentId) async {
    acceptedAssignmentIds.add(assignmentId);
  }

  @override
  Future<void> rejectAssignment({
    required int assignmentId,
    required int shipmentId,
    required String reason,
  }) async {
    rejectedAssignments.add((
      assignmentId: assignmentId,
      shipmentId: shipmentId,
      reason: reason,
    ));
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
