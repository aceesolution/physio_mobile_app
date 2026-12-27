import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'patient_detail_model.dart';
import 'patient_model.dart';

class PatientsApiService {
  PatientsApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<PatientsResponseModel> fetchPatients({int page = 1}) async {
    final response = await _client.get(
      ApiEndpoints.patients,
      queryParameters: <String, dynamic>{'page': page},
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load patients (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return PatientsResponseModel.fromJson(raw);
    }
    if (raw is Map) {
      return PatientsResponseModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /patients.',
    );
  }

  Future<PatientDetailModel> fetchPatientDetail(String id) async {
    final endpoint = ApiEndpoints.patientDetail(id);
    final response = await _client.get(endpoint);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load patient details (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return PatientDetailModel.fromJson(raw);
    }
    if (raw is Map) {
      return PatientDetailModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }
}
