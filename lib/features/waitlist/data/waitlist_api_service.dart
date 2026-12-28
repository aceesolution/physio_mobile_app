import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'appointment_options_model.dart';
import 'waitlist_model.dart';

class WaitlistApiService {
  WaitlistApiService({ApiClient? client}) : _client = client ?? ApiClient();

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

  Future<WaitlistResponseModel> fetchWaitlist() async {
    final response = await _client.get(ApiEndpoints.waitlist);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load waitlist (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return WaitlistResponseModel.fromJson(raw);
    }
    if (raw is Map) {
      return WaitlistResponseModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /waitlist.',
    );
  }

  Future<WaitlistEntryModel> createWaitlist({
    required String patient,
    String? physio,
    String? branch,
    String kind = 'session',
    List<int> weekdays = const <int>[],
    String when = 'any',
    String? fromDate,
    String? untilDate,
    String note = '',
  }) async {
    final trimmedPhysio = physio?.trim() ?? '';
    final trimmedBranch = branch?.trim() ?? '';
    final trimmedFromDate = fromDate?.trim() ?? '';
    final trimmedUntilDate = untilDate?.trim() ?? '';

    final payload = <String, dynamic>{
      'patient': patient.trim(),
      'physio': trimmedPhysio.isEmpty ? null : trimmedPhysio,
      if (trimmedBranch.isNotEmpty) 'branch': trimmedBranch,
      'kind': kind.trim(),
      'weekdays': weekdays,
      'when': when.trim(),
      if (trimmedFromDate.isNotEmpty) 'from_date': trimmedFromDate,
      'until_date': trimmedUntilDate.isEmpty ? null : trimmedUntilDate,
      'note': note.trim(),
    };

    final response = await _client.post(ApiEndpoints.waitlist, data: payload);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to add to waitlist (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return WaitlistEntryModel.fromJson(raw);
    }
    if (raw is Map) {
      return WaitlistEntryModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from POST /waitlist.',
    );
  }

  Future<void> deleteWaitlist(String id) async {
    final endpoint = ApiEndpoints.waitlistDetail(id);
    final response = await _client.delete(endpoint);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to remove from waitlist (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }
  }
}
