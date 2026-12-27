import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'dashboard_model.dart';

class DashboardApiService {
  DashboardApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<DashboardModel> fetchDashboard() async {
    final response = await _client.get(ApiEndpoints.dashboard);
    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load dashboard (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return DashboardModel.fromJson(raw);
    }
    if (raw is Map) {
      return DashboardModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /dashboard.',
    );
  }
}
