class DriverShipment {
  const DriverShipment({
    required this.id,
    required this.trackingCode,
    required this.senderName,
    required this.senderPhone,
    required this.pickupAddress,
    required this.receiverName,
    required this.receiverPhone,
    required this.deliveryAddress,
    required this.status,
    required this.createdAt,
    this.weightKg,
    this.codAmount,
    this.shippingFee,
    this.note,
    this.deliveredAt,
  });

  final int id;
  final String trackingCode;
  final String senderName;
  final String senderPhone;
  final String pickupAddress;
  final String receiverName;
  final String receiverPhone;
  final String deliveryAddress;
  final String status;
  final DateTime? createdAt;
  final num? weightKg;
  final num? codAmount;
  final num? shippingFee;
  final String? note;
  final DateTime? deliveredAt;

  factory DriverShipment.fromJson(Map<String, dynamic> json) {
    return DriverShipment(
      id: _readId(json['id'], 'id'),
      trackingCode: _readRequiredString(json['trackingCode'], 'trackingCode'),
      senderName: _readRequiredString(json['senderName'], 'senderName'),
      senderPhone: _readRequiredString(json['senderPhone'], 'senderPhone'),
      pickupAddress: _readRequiredString(
        json['pickupAddress'],
        'pickupAddress',
      ),
      receiverName: _readRequiredString(json['receiverName'], 'receiverName'),
      receiverPhone: _readRequiredString(
        json['receiverPhone'],
        'receiverPhone',
      ),
      deliveryAddress: _readRequiredString(
        json['deliveryAddress'],
        'deliveryAddress',
      ),
      status: _readRequiredString(json['status'], 'status'),
      createdAt: _readDate(json['createdAt']),
      weightKg: _readNumber(json['weightKg'], 'weightKg'),
      codAmount: _readNumber(json['codAmount'], 'codAmount'),
      shippingFee: _readNumber(json['shippingFee'], 'shippingFee'),
      note: json['note'] as String?,
      deliveredAt: _readDate(json['deliveredAt']),
    );
  }
}

class DriverShipmentPage {
  const DriverShipmentPage({
    required this.content,
    required this.page,
    required this.totalPages,
    required this.totalElements,
  });

  final List<DriverShipment> content;
  final int page;
  final int totalPages;
  final int totalElements;

  factory DriverShipmentPage.fromJson(Map<String, dynamic> json) {
    final rawContent = json['content'];
    if (rawContent is! List) {
      throw const FormatException(
        'Dữ liệu API không hợp lệ: thiếu danh sách vận đơn.',
      );
    }

    return DriverShipmentPage(
      content: rawContent.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException(
            'Dữ liệu API không hợp lệ: vận đơn không đúng định dạng.',
          );
        }
        return DriverShipment.fromJson(item);
      }).toList(),
      page: _readInt(json['number'], 'number'),
      totalPages: _readInt(json['totalPages'], 'totalPages'),
      totalElements: _readInt(json['totalElements'], 'totalElements'),
    );
  }
}

int _readId(Object? value, String field) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  throw FormatException('Dữ liệu API không hợp lệ: thiếu $field.');
}

int _readInt(Object? value, String field) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  throw FormatException('Dữ liệu API không hợp lệ: thiếu $field.');
}

String _readRequiredString(Object? value, String field) {
  if (value is String) return value;
  throw FormatException('Dữ liệu API không hợp lệ: thiếu $field.');
}

num? _readNumber(Object? value, String field) {
  if (value == null) return null;
  if (value is num) return value;
  if (value is String) {
    final parsed = num.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw FormatException(
    'Dữ liệu API không hợp lệ: $field không đúng định dạng.',
  );
}

DateTime? _readDate(Object? value) {
  if (value == null) return null;
  if (value is String) return DateTime.tryParse(value);
  throw const FormatException('Dữ liệu API không hợp lệ: ngày giờ không đúng.');
}
