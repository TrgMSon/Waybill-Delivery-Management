import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:mobile/config/api_config.dart';
import 'package:mobile/features/auth/service/auth_service.dart';
import 'package:mobile/features/home/models/driver_home_assignment.dart';

class DriverHomeService implements DriverHomeRepository {
  DriverHomeService({AuthService? authService})
    : _authService = authService ?? AuthService();

  final AuthService _authService;

  @override
  Future<DriverHomeData> loadHomeData() async {
    final accessToken = await _authService.getAccessToken();
    if (accessToken == null || accessToken.isEmpty) {
      throw const DriverHomeApiException(
        'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
      );
    }

    final headers = {
      'Accept': 'application/json',
      'Authorization': 'Bearer $accessToken',
    };

    final results = await Future.wait([
      _loadAssignments('OFFERED', headers),
      _loadAssignments('ACCEPTED', headers),
    ]);

    return DriverHomeData(
      offeredAssignments: results[0],
      acceptedAssignments: results[1]
          .where(
            (assignment) => const {
              'ASSIGNED',
              'PICKED_UP',
              'IN_TRANSIT',
              'DELIVERY_FAILED',
            }.contains(assignment.shipment.status),
          )
          .toList(),
    );
  }

  Future<List<DriverHomeAssignment>> _loadAssignments(
    String status,
    Map<String, String> headers,
  ) async {
    final assignmentsUri = Uri.parse('${ApiConfig.baseUrl}/assignments/my')
        .replace(
          queryParameters: {
            'status': status,
            'page': '0',
            'size': '5',
            'sort': 'offeredAt,desc',
          },
        );
    final page = await _getJson(assignmentsUri, headers);
    final content = page['content'];
    if (content is! List) {
      throw const FormatException(
        'Dữ liệu API không hợp lệ: danh sách phân công bị thiếu.',
      );
    }

    return Future.wait(
      content.map((item) async {
        if (item is! Map<String, dynamic>) {
          throw const FormatException(
            'Dữ liệu API không hợp lệ: phân công không đúng định dạng.',
          );
        }

        final shipmentId = item['shipmentId'];
        if (shipmentId is! num) {
          throw const FormatException(
            'Dữ liệu API không hợp lệ: thiếu mã vận đơn.',
          );
        }

        final shipmentJson = await _getJson(
          Uri.parse('${ApiConfig.baseUrl}/shipments/${shipmentId.toInt()}'),
          headers,
        );
        final shipment = DriverHomeShipment.fromJson(shipmentJson);
        return DriverHomeAssignment.fromJson(item, shipment);
      }),
    );
  }

  Future<Map<String, dynamic>> _getJson(
    Uri uri,
    Map<String, String> headers,
  ) async {
    var requestHeaders = Map<String, String>.of(headers);
    late http.Response response;
    try {
      response = await _sendGet(uri, requestHeaders);
    } on SocketException {
      throw const DriverHomeApiException(
        'Không thể kết nối máy chủ. Vui lòng kiểm tra mạng.',
      );
    } on http.ClientException {
      throw const DriverHomeApiException(
        'Không thể kết nối máy chủ. Vui lòng kiểm tra mạng.',
      );
    } on TimeoutException {
      throw const DriverHomeApiException(
        'Máy chủ phản hồi quá lâu. Vui lòng thử lại.',
      );
    }

    if (response.statusCode == 401) {
      final refreshedToken = await _authService.refreshAccessToken();
      if (refreshedToken == null) {
        throw const DriverHomeApiException(
          'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
        );
      }
      requestHeaders = {
        ...requestHeaders,
        'Authorization': 'Bearer $refreshedToken',
      };
      response = await _sendGet(uri, requestHeaders);
    }

    final Object? decoded;
    try {
      decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    } on FormatException {
      throw DriverHomeApiException(
        'Máy chủ trả về dữ liệu không hợp lệ (HTTP ${response.statusCode}).',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic>
          ? decoded['message']?.toString()
          : null;
      throw DriverHomeApiException(
        message ?? 'Không thể tải dữ liệu (HTTP ${response.statusCode}).',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'Dữ liệu API không hợp lệ: nội dung không đúng định dạng.',
      );
    }

    final data = decoded['data'];
    if (data is Map<String, dynamic>) {
      return data;
    }
    return decoded;
  }

  Future<http.Response> _sendGet(Uri uri, Map<String, String> headers) {
    return http.get(uri, headers: headers).timeout(ApiConfig.connectTimeout);
  }
}

abstract interface class DriverHomeRepository {
  Future<DriverHomeData> loadHomeData();
}

class DriverHomeData {
  const DriverHomeData({
    required this.offeredAssignments,
    required this.acceptedAssignments,
  });

  final List<DriverHomeAssignment> offeredAssignments;
  final List<DriverHomeAssignment> acceptedAssignments;
}

class DriverHomeApiException implements Exception {
  const DriverHomeApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
