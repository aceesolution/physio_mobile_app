import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../waitlist/data/appointment_options_model.dart';
import 'class_session_model.dart';

class ClassesApiService {
  ClassesApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<AppointmentOptionsModel> fetchAppointmentOptions() async {
    final response = await _client.get(ApiEndpoints.appointmentOptions);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load appointment options (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return AppointmentOptionsModel.fromJson(raw);
    }
    if (raw is Map) {
      return AppointmentOptionsModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /appointments/options.',
    );
  }

  Future<ClassesResponseModel> fetchClasses({String? from, String? to}) async {
    final query = <String, dynamic>{
      if (from != null && from.trim().isNotEmpty) 'from': from.trim(),
      if (to != null && to.trim().isNotEmpty) 'to': to.trim(),
    };
    final response = await _client.get(
      ApiEndpoints.classes,
      queryParameters: query.isNotEmpty ? query : null,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load classes (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ClassesResponseModel.fromJson(raw);
    }
    if (raw is Map) {
      return ClassesResponseModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /classes.',
    );
  }

  Future<ClassSessionModel> fetchClassDetail(String id) async {
    final endpoint = ApiEndpoints.classDetail(id);
    final response = await _client.get(endpoint);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load class details (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ClassSessionModel.fromJson(raw);
    }
    if (raw is Map) {
      return ClassSessionModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }

  Future<ClassSessionModel> addPatientToRoster({
    required String classId,
    required String patientId,
  }) async {
    final endpoint = ApiEndpoints.classRoster(classId);
    final response = await _client.post(
      endpoint,
      data: <String, dynamic>{'patient': patientId.trim()},
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to add patient to class (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ClassSessionModel.fromJson(raw);
    }
    if (raw is Map) {
      return ClassSessionModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }

  Future<ClassSessionModel> updateClass({
    required String id,
    required String title,
    required String start,
    required String end,
    String? physio,
    required int capacity,
    String notes = '',
  }) async {
    final endpoint = ApiEndpoints.classDetail(id);
    final trimmedPhysio = physio?.trim() ?? '';
    final response = await _client.patch(
      endpoint,
      data: <String, dynamic>{
        'title': title.trim(),
        'physio': trimmedPhysio.isEmpty ? null : trimmedPhysio,
        'start': start.trim(),
        'end': end.trim(),
        'capacity': capacity,
        'notes': notes.trim(),
      },
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to update class (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ClassSessionModel.fromJson(raw);
    }
    if (raw is Map) {
      return ClassSessionModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }

  Future<ClassSessionModel> cancelClass({
    required String id,
    required String reason,
  }) async {
    final endpoint = ApiEndpoints.classCancel(id);
    final response = await _client.post(
      endpoint,
      data: <String, dynamic>{'reason': reason.trim()},
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to cancel class (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ClassSessionModel.fromJson(raw);
    }
    if (raw is Map) {
      return ClassSessionModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }

  Future<ClassSessionModel> updateRosterStatus({
    required String classId,
    required String bookingId,
    required String status,
  }) async {
    final endpoint = ApiEndpoints.classRosterItem(classId, bookingId);
    final response = await _client.patch(
      endpoint,
      data: <String, dynamic>{'status': status.trim()},
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to update booking status (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ClassSessionModel.fromJson(raw);
    }
    if (raw is Map) {
      return ClassSessionModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }

  Future<List<ClassSessionModel>> createClass({
    required String title,
    required String start,
    required String end,
    String? branch,
    String? physio,
    int capacity = 8,
    String notes = '',
    int weeks = 1,
  }) async {
    final trimmedBranch = branch?.trim() ?? '';
    final trimmedPhysio = physio?.trim() ?? '';

    final payload = <String, dynamic>{
      'title': title.trim(),
      if (trimmedBranch.isNotEmpty) 'branch': trimmedBranch,
      'physio': trimmedPhysio.isEmpty ? null : trimmedPhysio,
      'start': start.trim(),
      'end': end.trim(),
      'capacity': capacity,
      'notes': notes.trim(),
      'weeks': weeks,
    };

    final response = await _client.post(ApiEndpoints.classes, data: payload);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to create class (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map) {
      final map = raw is Map<String, dynamic>
          ? raw
          : Map<String, dynamic>.from(raw);
      final nestedList = map['classes'];
      if (nestedList is List) {
        return nestedList
            .whereType<Map>()
            .map(
              (item) => ClassSessionModel.fromJson(
                item is Map<String, dynamic>
                    ? item
                    : Map<String, dynamic>.from(item),
              ),
            )
            .toList();
      }
      return <ClassSessionModel>[ClassSessionModel.fromJson(map)];
    }

    if (raw is List) {
      return raw
          .whereType<Map>()
          .map(
            (item) => ClassSessionModel.fromJson(
              item is Map<String, dynamic>
                  ? item
                  : Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    }

    throw const ApiException(
      message: 'Unexpected response format from POST /classes.',
    );
  }
}
