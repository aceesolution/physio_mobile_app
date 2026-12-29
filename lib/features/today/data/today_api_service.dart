import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../appointments/data/appointment_booking_models.dart';
import '../../dashboard/data/dashboard_model.dart';
import '../../waitlist/data/appointment_options_model.dart';
import 'appointment_requests_model.dart';

typedef TodayApiPayload = ({
  DashboardModel dashboard,
  AppointmentOptionsModel options,
  AppointmentRequestsResponseModel requests,
  AppointmentCalendarResponseModel? calendar,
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

    final dashboard = DashboardModel.fromJson(
      _asMap(responses[0].data, ApiEndpoints.dashboard),
    );
    final options = AppointmentOptionsModel.fromJson(
      _asMap(responses[1].data, ApiEndpoints.appointmentOptions),
    );
    final requests = AppointmentRequestsResponseModel.fromJson(
      _asMap(responses[2].data, ApiEndpoints.appointmentRequests),
    );

    AppointmentCalendarResponseModel? calendar;
    if (options.today.isNotEmpty) {
      try {
        final branchId = options.mainBranch?.id ?? '';
        final calResponse = await _client.get(
          ApiEndpoints.appointmentCalendar,
          queryParameters: <String, dynamic>{
            'start': options.today,
            'days': 1,
            if (branchId.isNotEmpty) 'branch': branchId,
          },
        );
        final statusCode = calResponse.statusCode ?? 0;
        if (statusCode >= 200 && statusCode < 300) {
          calendar = AppointmentCalendarResponseModel.fromJson(
            _asMap(calResponse.data, ApiEndpoints.appointmentCalendar),
          );
        }
      } catch (_) {
        // Supplemental full-day queue; dashboard data still loads cleanly.
      }
    }

    return (
      dashboard: dashboard,
      options: options,
      requests: requests,
      calendar: calendar,
    );
  }

  Map<String, dynamic> _asMap(dynamic data, String endpoint) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }
}
