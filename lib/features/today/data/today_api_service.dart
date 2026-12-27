import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';

typedef TodayApiPayload = ({
  Map<String, dynamic> dashboard,
  Map<String, dynamic> options,
  Map<String, dynamic> requests,
});

class TodayApiService {
  TodayApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<TodayApiPayload> fetchToday() async {
    final responses = await Future.wait([
      _client.get(ApiEndpoints.dashboard),
      _client.get(ApiEndpoints.appointmentOptions),
      _client.get(ApiEndpoints.appointmentRequests),
    ]);

    return (
      dashboard: _asMap(responses[0].data, ApiEndpoints.dashboard),
      options: _asMap(responses[1].data, ApiEndpoints.appointmentOptions),
      requests: _asMap(responses[2].data, ApiEndpoints.appointmentRequests),
    );
  }

  Map<String, dynamic> _asMap(dynamic data, String endpoint) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }
}
