import 'package:mobile/config/api_config.dart';
import 'package:mobile/core/network/authenticated_api_client.dart';
import 'package:mobile/features/shipments/models/driver_shipment.dart';

abstract interface class DriverShipmentRepository {
  Future<DriverShipmentPage> getShipments({
    required int page,
    required String? status,
  });

  Future<DriverShipment> getShipment(int shipmentId);
}

class DriverShipmentService implements DriverShipmentRepository {
  DriverShipmentService({AuthenticatedApiClient? apiClient})
    : _apiClient = apiClient ?? AuthenticatedApiClient();

  final AuthenticatedApiClient _apiClient;

  @override
  Future<DriverShipmentPage> getShipments({
    required int page,
    required String? status,
  }) async {
    final queryParameters = <String, String>{
      'page': '$page',
      'size': '10',
      'sort': 'createdAt,desc',
    };
    if (status case final status?) {
      queryParameters['status'] = status;
    }
    final response = await _apiClient.getJson(
      Uri.parse('${ApiConfig.baseUrl}/shipments')
          .replace(queryParameters: queryParameters),
    );
    return DriverShipmentPage.fromJson(response);
  }

  @override
  Future<DriverShipment> getShipment(int shipmentId) async {
    final response = await _apiClient.getJson(
      Uri.parse('${ApiConfig.baseUrl}/shipments/$shipmentId'),
    );
    return DriverShipment.fromJson(response);
  }
}
