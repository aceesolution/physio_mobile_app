import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'patient_detail_model.dart';
import 'patient_form_options_model.dart';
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

  Future<PatientsResponseModel> searchPatients(String query) async {
    final trimmed = query.trim();
    final response = await _client.get(
      ApiEndpoints.patients,
      queryParameters: trimmed.isNotEmpty
          ? <String, dynamic>{'q': trimmed}
          : null,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to search patients (HTTP $statusCode).',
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

  Future<PatientFormSettingsModel> fetchPatientFormSettings() async {
    final response = await _client.get(ApiEndpoints.patientFormSettings);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load patient form settings (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return PatientFormSettingsModel.fromJson(raw);
    }
    if (raw is Map) {
      return PatientFormSettingsModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /settings/patient-form.',
    );
  }

  Future<List<PatientPhysioOptionModel>> fetchPatientPhysios() async {
    final response = await _client.get(ApiEndpoints.patientPhysios);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load physiotherapists (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    List<dynamic>? list;
    if (raw is List) {
      list = raw;
    } else if (raw is Map && raw['results'] is List) {
      list = raw['results'] as List;
    }

    if (list != null) {
      return list
          .whereType<Map>()
          .map(
            (item) => PatientPhysioOptionModel.fromJson(
              item is Map<String, dynamic>
                  ? item
                  : Map<String, dynamic>.from(item),
            ),
          )
          .where((item) => item.id.isNotEmpty && item.name.isNotEmpty)
          .toList();
    }

    throw const ApiException(
      message: 'Unexpected response format from /patients/physios.',
    );
  }

  Future<List<PatientModel>> checkDuplicates({
    String phone = '',
    String firstName = '',
    String lastName = '',
    int? ageYears,
    String? dob,
  }) async {
    final trimmedPhone = phone.trim();
    final trimmedFirst = firstName.trim();
    final trimmedLast = lastName.trim();
    final trimmedDob = dob?.trim() ?? '';

    final payload = <String, dynamic>{
      if (trimmedPhone.isNotEmpty) 'phone': trimmedPhone,
      if (trimmedFirst.isNotEmpty) 'first_name': trimmedFirst,
      if (trimmedLast.isNotEmpty) 'last_name': trimmedLast,
      'age_years': ?ageYears,
      if (trimmedDob.isNotEmpty) 'dob': trimmedDob,
    };

    final response = await _client.post(
      ApiEndpoints.patientDuplicates,
      data: payload,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to check duplicate patients (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    List<dynamic>? list;
    if (raw is List) {
      list = raw;
    } else if (raw is Map) {
      final map = raw is Map<String, dynamic>
          ? raw
          : Map<String, dynamic>.from(raw);
      for (final key in const <String>['duplicates', 'matches', 'results']) {
        final candidate = map[key];
        if (candidate is List) {
          list = candidate;
          break;
        }
      }
      if (list == null) {
        return const <PatientModel>[];
      }
    }

    if (list != null) {
      return list
          .whereType<Map>()
          .map(
            (item) => PatientModel.fromJson(
              item is Map<String, dynamic>
                  ? item
                  : Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    }

    throw const ApiException(
      message: 'Unexpected response format from /patients/duplicates.',
    );
  }
}
