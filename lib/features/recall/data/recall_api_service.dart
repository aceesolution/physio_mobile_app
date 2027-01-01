import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'recall_model.dart';

class RecallApiService {
  RecallApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<RecallResponseModel> fetchRecallList() async {
    final response = await _client.get(ApiEndpoints.recall);
    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load recall list (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return RecallResponseModel.fromJson(raw);
    }
    if (raw is Map) {
      return RecallResponseModel.fromJson(Map<String, dynamic>.from(raw));
    }
    if (raw is List) {
      return RecallResponseModel.fromJson(<String, dynamic>{'results': raw});
    }
    throw ApiException(
      message: 'Unexpected response format from ${ApiEndpoints.recall}.',
      rawData: raw,
    );
  }
}
