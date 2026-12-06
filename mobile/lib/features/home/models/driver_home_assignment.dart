class DriverHomeAssignment {
  const DriverHomeAssignment({
    required this.id,
    required this.status,
    required this.shipment,
  });

  final int id;
  final String status;
  final DriverHomeShipment shipment;

  factory DriverHomeAssignment.fromJson(
    Map<String, dynamic> json,
    DriverHomeShipment shipment,
  ) {
    return DriverHomeAssignment(
      id: _readId(json['id'], 'assignment.id'),
      status: _readString(json['status'], 'assignment.status'),
      shipment: shipment,
    );
  }
}

class DriverHomeShipment {
  const DriverHomeShipment({
    required this.id,
    required this.trackingCode,
    required this.receiverName,
    required this.receiverPhone,
    required this.deliveryAddress,
    required this.status,
    required this.codAmount,
  });

  final int id;
  final String trackingCode;
  final String receiverName;
  final String receiverPhone;
  final String deliveryAddress;
  final String status;
  final num? codAmount;

  factory DriverHomeShipment.fromJson(Map<String, dynamic> json) {
    return DriverHomeShipment(
      id: _readId(json['id'], 'shipment.id'),
      trackingCode: _readString(json['trackingCode'], 'shipment.trackingCode'),
      receiverName: _readString(json['receiverName'], 'shipment.receiverName'),
      receiverPhone: _readString(
        json['receiverPhone'],
        'shipment.receiverPhone',
      ),
      deliveryAddress: _readString(
        json['deliveryAddress'],
        'shipment.deliveryAddress',
      ),
      status: _readString(json['status'], 'shipment.status'),
      codAmount: _readAmount(json['codAmount']),
    );
  }
}

int _readId(Object? value, String field) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  throw FormatException('Dữ liệu API không hợp lệ: thiếu $field.');
}

String _readString(Object? value, String field) {
  if (value is String) return value;
  throw FormatException('Dữ liệu API không hợp lệ: thiếu $field.');
}

num? _readAmount(Object? value) {
  if (value == null) return null;
  if (value is num) return value;
  if (value is String) {
    final amount = num.tryParse(value);
    if (amount != null) return amount;
  }
  throw const FormatException(
    'Dữ liệu API không hợp lệ: giá trị COD không đúng định dạng.',
  );
}
