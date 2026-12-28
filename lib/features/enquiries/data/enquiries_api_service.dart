import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'enquiry_model.dart';

class EnquiriesApiService {
  EnquiriesApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<EnquiriesResponseModel> fetchEnquiries({String status = ''}) async {
    final trimmedStatus = status.trim();
    final response = await _client.get(
      ApiEndpoints.enquiries,
      queryParameters: trimmedStatus.isNotEmpty
          ? <String, dynamic>{'status': trimmedStatus}
          : null,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load enquiries (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return EnquiriesResponseModel.fromJson(raw);
    }
    if (raw is Map) {
      return EnquiriesResponseModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /enquiries.',
    );
  }

  Future<EnquiryModel> updateEnquiryStatus({
    required String id,
    required String status,
  }) async {
    final endpoint = ApiEndpoints.enquiryDetail(id);
    final response = await _client.patch(
      endpoint,
      data: <String, dynamic>{'status': status.trim()},
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to update enquiry status (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return EnquiryModel.fromJson(raw);
    }
    if (raw is Map) {
      return EnquiryModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }
}
