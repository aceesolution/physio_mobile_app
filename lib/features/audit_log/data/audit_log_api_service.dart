import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'audit_log_model.dart';

class AuditLogApiService {
  AuditLogApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<AuditEventOptionsModel> fetchOptions() async {
    final response = await _client.get(ApiEndpoints.auditEventOptions);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load audit log filters (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return AuditEventOptionsModel.fromJson(raw);
    }
    if (raw is Map) {
      return AuditEventOptionsModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /audit-events/options.',
    );
  }

  Future<AuditEventsResponseModel> fetchEvents({
    int page = 1,
    String? action,
    String? module,
    String? actor,
    String? from,
    String? to,
    String? q,
  }) async {
    final queryParams = <String, dynamic>{'page': page};

    void putIfNotEmpty(String key, String? value) {
      final trimmed = value?.trim() ?? '';
      if (trimmed.isNotEmpty) {
        queryParams[key] = trimmed;
      }
    }

    putIfNotEmpty('action', action);
    putIfNotEmpty('module', module);
    putIfNotEmpty('actor', actor);
    putIfNotEmpty('from', from);
    putIfNotEmpty('to', to);
    putIfNotEmpty('q', q);

    final response = await _client.get(
      ApiEndpoints.auditEvents,
      queryParameters: queryParams,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load audit events (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return AuditEventsResponseModel.fromJson(raw);
    }
    if (raw is Map) {
      return AuditEventsResponseModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /audit-events.',
    );
  }
}
