import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../waitlist/data/appointment_options_model.dart';
import 'appointment_booking_models.dart';

class AppointmentsApiService {
  AppointmentsApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<AppointmentOptionsModel> fetchOptions() async {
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

  Future<AppointmentsResponseModel> fetchAppointments({
    int page = 1,
    String? from,
    String? to,
    String? physio,
    String? status,
    String? patient,
    String? episode,
  }) async {
    final trimmedFrom = from?.trim() ?? '';
    final trimmedTo = to?.trim() ?? '';
    final trimmedPhysio = physio?.trim() ?? '';
    final trimmedStatus = status?.trim() ?? '';
    final trimmedPatient = patient?.trim() ?? '';
    final trimmedEpisode = episode?.trim() ?? '';

    final query = <String, dynamic>{
      'page': page,
      if (trimmedFrom.isNotEmpty) 'from': trimmedFrom,
      if (trimmedTo.isNotEmpty) 'to': trimmedTo,
      if (trimmedPhysio.isNotEmpty) 'physio': trimmedPhysio,
      if (trimmedStatus.isNotEmpty) 'status': trimmedStatus,
      if (trimmedPatient.isNotEmpty) 'patient': trimmedPatient,
      if (trimmedEpisode.isNotEmpty) 'episode': trimmedEpisode,
    };

    final response = await _client.get(
      ApiEndpoints.appointments,
      queryParameters: query,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load appointments (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return AppointmentsResponseModel.fromJson(raw);
    }
    if (raw is Map) {
      return AppointmentsResponseModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /appointments.',
    );
  }

  Future<AppointmentModel> fetchAppointmentDetail(String id) async {
    final endpoint = ApiEndpoints.appointmentDetail(id);
    final response = await _client.get(endpoint);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load appointment details (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return AppointmentModel.fromJson(raw);
    }
    if (raw is Map) {
      return AppointmentModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }

  Future<AppointmentModel> updateAppointmentStatus({
    required String id,
    required String status,
    String reason = '',
  }) async {
    final endpoint = ApiEndpoints.appointmentStatus(id);
    final response = await _client.post(
      endpoint,
      data: <String, dynamic>{'status': status.trim(), 'reason': reason.trim()},
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to update appointment status (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return AppointmentModel.fromJson(raw);
    }
    if (raw is Map) {
      return AppointmentModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }

  Future<AppointmentCalendarResponseModel> fetchCalendar({
    required String start,
    int days = 1,
    String? branch,
  }) async {
    final trimmedStart = start.trim();
    final trimmedBranch = branch?.trim() ?? '';
    final query = <String, dynamic>{
      if (trimmedStart.isNotEmpty) 'start': trimmedStart,
      'days': days,
      if (trimmedBranch.isNotEmpty) 'branch': trimmedBranch,
    };

    final response = await _client.get(
      ApiEndpoints.appointmentCalendar,
      queryParameters: query,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load calendar (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return AppointmentCalendarResponseModel.fromJson(raw);
    }
    if (raw is Map) {
      return AppointmentCalendarResponseModel.fromJson(
        Map<String, dynamic>.from(raw),
      );
    }

    throw const ApiException(
      message: 'Unexpected response format from /appointments/calendar.',
    );
  }

  Future<AppointmentSlotsResponseModel> fetchSlots({
    required String date,
    String? kind,
    String? branch,
    String? physio,
  }) async {
    final trimmedDate = date.trim();
    final trimmedKind = kind?.trim() ?? '';
    final trimmedBranch = branch?.trim() ?? '';
    final trimmedPhysio = physio?.trim() ?? '';

    final query = <String, dynamic>{
      if (trimmedDate.isNotEmpty) 'date': trimmedDate,
      if (trimmedKind.isNotEmpty) 'kind': trimmedKind,
      if (trimmedBranch.isNotEmpty) 'branch': trimmedBranch,
      if (trimmedPhysio.isNotEmpty) 'physio': trimmedPhysio,
    };

    final response = await _client.get(
      ApiEndpoints.appointmentSlots,
      queryParameters: query,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load available slots (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return AppointmentSlotsResponseModel.fromJson(raw);
    }
    if (raw is Map) {
      return AppointmentSlotsResponseModel.fromJson(
        Map<String, dynamic>.from(raw),
      );
    }

    throw const ApiException(
      message: 'Unexpected response format from /appointments/slots.',
    );
  }

  Future<AppointmentModel> createAppointment({
    required String patient,
    required String start,
    String? physio,
    String? branch,
    String kind = 'session',
    String? end,
    String notes = '',
    String source = 'reception',
  }) async {
    final trimmedPhysio = physio?.trim() ?? '';
    final trimmedBranch = branch?.trim() ?? '';
    final trimmedEnd = end?.trim() ?? '';

    final payload = <String, dynamic>{
      'patient': patient.trim(),
      'physio': trimmedPhysio.isEmpty ? null : trimmedPhysio,
      if (trimmedBranch.isNotEmpty) 'branch': trimmedBranch,
      'kind': kind.trim(),
      'start': start.trim(),
      if (trimmedEnd.isNotEmpty) 'end': trimmedEnd,
      'notes': notes.trim(),
      'source': source.trim(),
    };

    final response = await _client.post(
      ApiEndpoints.appointments,
      data: payload,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to book appointment (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return AppointmentModel.fromJson(raw);
    }
    if (raw is Map) {
      return AppointmentModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from POST /appointments.',
    );
  }

  Future<AppointmentSeriesResultModel> createAppointmentSeries({
    required String patient,
    required String start,
    required int count,
    String pattern = 'daily',
    List<int> weekdays = const <int>[],
    String? physio,
    String? branch,
    String kind = 'session',
    String notes = '',
    String source = 'reception',
    bool preview = false,
  }) async {
    final trimmedPhysio = physio?.trim() ?? '';
    final trimmedBranch = branch?.trim() ?? '';

    final payload = <String, dynamic>{
      'patient': patient.trim(),
      'physio': trimmedPhysio.isEmpty ? null : trimmedPhysio,
      if (trimmedBranch.isNotEmpty) 'branch': trimmedBranch,
      'kind': kind.trim(),
      'start': start.trim(),
      'count': count,
      'pattern': pattern.trim(),
      if (pattern == 'weekdays' && weekdays.isNotEmpty) 'weekdays': weekdays,
      'notes': notes.trim(),
      'source': source.trim(),
      'preview': preview,
    };

    final response = await _client.post(
      ApiEndpoints.appointmentSeries,
      data: payload,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to book course of visits (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return AppointmentSeriesResultModel.fromJson(raw);
    }
    if (raw is Map) {
      return AppointmentSeriesResultModel.fromJson(
        Map<String, dynamic>.from(raw),
      );
    }
    if (raw is List) {
      final parsed = raw
          .whereType<Map>()
          .map(
            (item) => AppointmentModel.fromJson(
              item is Map<String, dynamic>
                  ? item
                  : Map<String, dynamic>.from(item),
            ),
          )
          .toList();
      return AppointmentSeriesResultModel(
        appointments: parsed,
        skippedCount: 0,
      );
    }

    throw const ApiException(
      message: 'Unexpected response format from POST /appointments/series.',
    );
  }
}
