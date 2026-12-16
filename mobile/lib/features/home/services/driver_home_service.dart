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
    final results = await Future.wait([
      _loadAssignments('OFFERED'),
      _loadAssignments('ACCEPTED'),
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

  @override
  Future<void> acceptAssignment(int assignmentId) {
    return _postJson(
      Uri.parse('${ApiConfig.baseUrl}/assignments/$assignmentId/accept'),
    );
  }

  @override
  Future<void> rejectAssignment({
    required int assignmentId,
    required int shipmentId,
    required String reason,
  }) {
    return _postJson(
      Uri.parse('${ApiConfig.baseUrl}/assignments/$assignmentId/reject'),
      body: {'shipmentId': shipmentId, 'reason': reason},
    );
  }

  Future<List<DriverHomeAssignment>> _loadAssignments(String status) async {
    final assignmentsUri = Uri.parse('${ApiConfig.baseUrl}/assignments/my')
        .replace(
          queryParameters: {
            'status': status,
            'page': '0',
            'size': '5',
            'sort': 'offeredAt,desc',
          },
        );
    final page = await _getJson(assignmentsUri);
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
        );
        final shipment = DriverHomeShipment.fromJson(shipmentJson);
        return DriverHomeAssignment.fromJson(item, shipment);
      }),
    );
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) {
    return _requestJson(uri);
  }

  Future<void> _postJson(Uri uri, {Object? body}) async {
    await _requestJson(uri, method: 'POST', body: body);
  }

  Future<Map<String, dynamic>> _requestJson(
    Uri uri, {
    String method = 'GET',
    Object? body,
  }) async {
    final accessToken = await _authService.getAccessToken();
    if (accessToken == null || accessToken.isEmpty) {
      throw const DriverHomeApiException(
        'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
      );
    }

    var requestHeaders = <String, String>{
      'Accept': 'application/json',
      'Authorization': 'Bearer $accessToken',
      if (body != null) 'Content-Type': 'application/json',
    };
    late http.Response response;
    try {
      response = await _sendRequest(
        uri,
        method: method,
        headers: requestHeaders,
        body: body,
      );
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
      final String? refreshedToken;
      try {
        refreshedToken = await _authService.refreshAccessToken();
      } on SocketException {
        throw const DriverHomeApiException(
          'Không thể kết nối máy chủ. Vui lòng kiểm tra mạng.',
        );
      } on TimeoutException {
        throw const DriverHomeApiException(
          'Máy chủ phản hồi quá lâu. Vui lòng thử lại.',
        );
      }
      if (refreshedToken == null) {
        throw const DriverHomeApiException(
          'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
        );
      }
      requestHeaders = {
        ...requestHeaders,
        'Authorization': 'Bearer $refreshedToken',
      };
      try {
        response = await _sendRequest(
          uri,
          method: method,
          headers: requestHeaders,
          body: body,
        );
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

    if (decoded is Map<String, dynamic> && decoded['success'] == false) {
      throw DriverHomeApiException(
        decoded['message']?.toString() ?? 'Không thể thực hiện thao tác.',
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

  Future<http.Response> _sendRequest(
    Uri uri, {
    required String method,
    required Map<String, String> headers,
    Object? body,
  }) {
    final request = method == 'POST'
        ? http.post(
            uri,
            headers: headers,
            body: body == null ? null : jsonEncode(body),
          )
        : http.get(uri, headers: headers);
    return request.timeout(ApiConfig.connectTimeout);
  }
}

abstract interface class DriverHomeRepository {
  Future<DriverHomeData> loadHomeData();

  Future<void> acceptAssignment(int assignmentId);

  Future<void> rejectAssignment({
    required int assignmentId,
    required int shipmentId,
    required String reason,
  });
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
