import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'referrals_model.dart';

class ReferralsApiService {
  ReferralsApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<ReferralsResponseModel> fetchReferrals({
    String? status,
    String? q,
    String? messages,
    String? doctor,
    String? patient,
    int page = 1,
  }) async {
    final trimmedStatus = status?.trim() ?? '';
    final trimmedQ = q?.trim() ?? '';
    final trimmedMessages = messages?.trim() ?? '';
    final trimmedDoctor = doctor?.trim() ?? '';
    final trimmedPatient = patient?.trim() ?? '';

    final query = <String, dynamic>{
      'page': page,
      if (trimmedStatus.isNotEmpty) 'status': trimmedStatus,
      if (trimmedQ.isNotEmpty) 'q': trimmedQ,
      if (trimmedMessages.isNotEmpty) 'messages': trimmedMessages,
      if (trimmedDoctor.isNotEmpty) 'doctor': trimmedDoctor,
      if (trimmedPatient.isNotEmpty) 'patient': trimmedPatient,
    };

    final response = await _client.get(
      ApiEndpoints.referrals,
      queryParameters: query,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load referrals (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ReferralsResponseModel.fromJson(raw);
    }
    if (raw is Map) {
      return ReferralsResponseModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /referrals.',
    );
  }

  Future<ReferralModel> createReferral({
    required String patientName,
    String? doctorId,
    String? phone,
    int? age,
    String? gender,
    String? diagnosis,
    String? precautions,
    String? notes,
    String urgency = 'routine',
  }) async {
    final trimmedDoctor = doctorId?.trim() ?? '';
    final trimmedPhone = phone?.trim() ?? '';
    final trimmedGender = gender?.trim() ?? '';
    final trimmedDiagnosis = diagnosis?.trim() ?? '';
    final trimmedPrecautions = precautions?.trim() ?? '';
    final trimmedNotes = notes?.trim() ?? '';

    final body = <String, dynamic>{
      if (trimmedDoctor.isNotEmpty) 'doctor': trimmedDoctor,
      'patient_name': patientName.trim(),
      if (trimmedPhone.isNotEmpty) 'phone': trimmedPhone,
      'age': ?age,
      if (trimmedGender.isNotEmpty) 'gender': trimmedGender,
      if (trimmedDiagnosis.isNotEmpty) 'diagnosis': trimmedDiagnosis,
      if (trimmedPrecautions.isNotEmpty) 'precautions': trimmedPrecautions,
      if (trimmedNotes.isNotEmpty) 'notes': trimmedNotes,
      if (urgency.trim().isNotEmpty) 'urgency': urgency.trim(),
    };

    final response = await _client.post(ApiEndpoints.referrals, data: body);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to create referral (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ReferralModel.fromJson(raw);
    }
    if (raw is Map) {
      return ReferralModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from POST /referrals.',
    );
  }

  Future<ReferralDetailModel> fetchReferralDetail(String id) async {
    final endpoint = ApiEndpoints.referralDetail(id);
    final response = await _client.get(endpoint);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load referral details (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ReferralDetailModel.fromJson(raw);
    }
    if (raw is Map) {
      return ReferralDetailModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }

  Future<ReferralModel> updateReferralStatus({
    required String id,
    required String status,
  }) async {
    final endpoint = ApiEndpoints.referralStatus(id);
    final response = await _client.post(
      endpoint,
      data: <String, dynamic>{'status': status.trim()},
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to update referral status (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ReferralModel.fromJson(raw);
    }
    if (raw is Map) {
      return ReferralModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(
      message: 'Unexpected response format from POST $endpoint.',
    );
  }

  Future<List<DoctorChoiceModel>> fetchDoctorChoices({
    String? q,
    String? status,
  }) async {
    final trimmedQ = q?.trim() ?? '';
    final trimmedStatus = status?.trim() ?? '';
    final query = <String, dynamic>{
      if (trimmedQ.isNotEmpty) 'q': trimmedQ,
      if (trimmedStatus.isNotEmpty) 'status': trimmedStatus,
    };

    final response = await _client.get(
      ApiEndpoints.doctorsChoices,
      queryParameters: query.isEmpty ? null : query,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load doctors (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map(
            (item) => DoctorChoiceModel.fromJson(
              item is Map<String, dynamic>
                  ? item
                  : Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false);
    }

    throw const ApiException(
      message: 'Unexpected response format from /doctors/choices.',
    );
  }

  Future<List<ReferralDoctorModel>> fetchDoctors({
    String? q,
    String? status,
  }) async {
    final trimmedQ = q?.trim() ?? '';
    final trimmedStatus = status?.trim() ?? '';
    final query = <String, dynamic>{
      if (trimmedQ.isNotEmpty) 'q': trimmedQ,
      if (trimmedStatus.isNotEmpty) 'status': trimmedStatus,
    };

    final response = await _client.get(
      ApiEndpoints.doctors,
      queryParameters: query.isEmpty ? null : query,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load doctors (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map(
            (item) => ReferralDoctorModel.fromJson(
              item is Map<String, dynamic>
                  ? item
                  : Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false);
    }

    throw const ApiException(
      message: 'Unexpected response format from /doctors.',
    );
  }

  Future<ReferralDoctorModel> createDoctor({
    required String name,
    String? phone,
    String? email,
    String? nmcNumber,
    String? specialty,
    String? qualification,
    String? hospital,
    bool notifyEmail = true,
    bool notifySms = true,
    String? notes,
  }) async {
    final body = <String, dynamic>{
      'name': name.trim(),
      'phone': phone?.trim() ?? '',
      'email': email?.trim() ?? '',
      'nmc_number': nmcNumber?.trim() ?? '',
      'specialty': specialty?.trim() ?? '',
      'qualification': qualification?.trim() ?? '',
      'hospital': hospital?.trim() ?? '',
      'notify_email': notifyEmail,
      'notify_sms': notifySms,
      'notes': notes?.trim() ?? '',
    };

    final response = await _client.post(ApiEndpoints.doctors, data: body);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to add doctor (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ReferralDoctorModel.fromJson(raw);
    }
    if (raw is Map) {
      return ReferralDoctorModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from POST /doctors.',
    );
  }

  Future<ReferralDoctorModel> updateDoctor({
    required String id,
    String? name,
    String? phone,
    String? email,
    String? nmcNumber,
    String? specialty,
    String? qualification,
    String? hospital,
    bool? notifyEmail,
    bool? notifySms,
    String? notes,
  }) async {
    final endpoint = ApiEndpoints.doctorDetail(id);
    final body = <String, dynamic>{
      if (name != null) 'name': name.trim(),
      if (phone != null) 'phone': phone.trim(),
      if (email != null) 'email': email.trim(),
      if (nmcNumber != null) 'nmc_number': nmcNumber.trim(),
      if (specialty != null) 'specialty': specialty.trim(),
      if (qualification != null) 'qualification': qualification.trim(),
      if (hospital != null) 'hospital': hospital.trim(),
      'notify_email': ?notifyEmail,
      'notify_sms': ?notifySms,
      if (notes != null) 'notes': notes.trim(),
    };

    final response = await _client.patch(endpoint, data: body);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to update doctor (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ReferralDoctorModel.fromJson(raw);
    }
    if (raw is Map) {
      return ReferralDoctorModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(
      message: 'Unexpected response format from PATCH $endpoint.',
    );
  }

  Future<ReferralDoctorModel> disableDoctor(String id) async {
    final endpoint = ApiEndpoints.doctorDisable(id);
    final response = await _client.post(endpoint);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to disable doctor (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ReferralDoctorModel.fromJson(raw);
    }
    if (raw is Map) {
      return ReferralDoctorModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(
      message: 'Unexpected response format from POST $endpoint.',
    );
  }

  Future<ReferralDoctorPortalResultModel> createDoctorPortal({
    required String name,
    required String email,
    required String password,
    String? nmcNumber,
    String? phone,
    String? specialty,
    String? hospital,
    String? doctorId,
  }) async {
    final trimmedDoctorId = doctorId?.trim() ?? '';
    final body = <String, dynamic>{
      if (trimmedDoctorId.isNotEmpty) 'doctor': trimmedDoctorId,
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
      'nmc_number': nmcNumber?.trim() ?? '',
      'phone': phone?.trim() ?? '',
      'specialty': specialty?.trim() ?? '',
      'hospital': hospital?.trim() ?? '',
    };

    final response = await _client.post(ApiEndpoints.doctorsPortal, data: body);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to create doctor portal (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ReferralDoctorPortalResultModel.fromJson(raw);
    }
    if (raw is Map) {
      return ReferralDoctorPortalResultModel.fromJson(
        Map<String, dynamic>.from(raw),
      );
    }

    throw const ApiException(
      message: 'Unexpected response format from POST /doctors/portal.',
    );
  }

  Future<DoctorGreetingResultModel> sendDoctorGreeting({
    required String festival,
    required bool send,
  }) async {
    final response = await _client.post(
      ApiEndpoints.doctorsGreeting,
      data: <String, dynamic>{
        'festival': festival.trim(),
        'send': send,
      },
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to process festival greeting (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return DoctorGreetingResultModel.fromJson(raw);
    }
    if (raw is Map) {
      return DoctorGreetingResultModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from POST /doctors/greeting.',
    );
  }

  Future<ReferralReportModel> fetchReferralReport({
    int? month,
    int? year,
  }) async {
    final query = <String, dynamic>{
      'month': ?month,
      'year': ?year,
    };

    final response = await _client.get(
      ApiEndpoints.referralReport,
      queryParameters: query.isEmpty ? null : query,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load top referrers report (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ReferralReportModel.fromJson(raw);
    }
    if (raw is Map) {
      return ReferralReportModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /referrals/report.',
    );
  }

  Future<ReferralSettingsModel> fetchReferralSettings() async {
    final response = await _client.get(ApiEndpoints.referralSettings);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load referral settings (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ReferralSettingsModel.fromJson(raw);
    }
    if (raw is Map) {
      return ReferralSettingsModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /settings/referrals.',
    );
  }

  Future<ReferralSettingsModel> updateReferralSettings({
    bool? shareDiagnosis,
    bool? sharePlan,
    bool? shareProgress,
    bool? shareAttendance,
    bool? shareDischarge,
    int? progressEvery,
    int? dropAfterDays,
    bool? smsDoctors,
    String? smsLanguage,
    bool? monthlyEmail,
  }) async {
    final body = <String, dynamic>{
      'share_diagnosis': ?shareDiagnosis,
      'share_plan': ?sharePlan,
      'share_progress': ?shareProgress,
      'share_attendance': ?shareAttendance,
      'share_discharge': ?shareDischarge,
      'progress_every': ?progressEvery,
      'drop_after_days': ?dropAfterDays,
      'sms_doctors': ?smsDoctors,
      if (smsLanguage != null && smsLanguage.trim().isNotEmpty)
        'sms_language': smsLanguage.trim(),
      'monthly_email': ?monthlyEmail,
    };

    final response = await _client.patch(
      ApiEndpoints.referralSettings,
      data: body,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to save referral settings (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ReferralSettingsModel.fromJson(raw);
    }
    if (raw is Map) {
      return ReferralSettingsModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from PATCH /settings/referrals.',
    );
  }

  Future<List<NotificationTemplateModel>> fetchNotificationTemplates({
    String? group,
  }) async {
    final trimmedGroup = group?.trim() ?? '';
    final response = await _client.get(
      ApiEndpoints.notificationTemplates,
      queryParameters: trimmedGroup.isNotEmpty
          ? <String, dynamic>{'group': trimmedGroup}
          : null,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load SMS templates (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map(
            (item) => NotificationTemplateModel.fromJson(
              item is Map<String, dynamic>
                  ? item
                  : Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false);
    }

    throw const ApiException(
      message:
          'Unexpected response format from /settings/notification-templates.',
    );
  }

  Future<NotificationTemplateModel> updateNotificationTemplate({
    required String id,
    String? body,
    bool? active,
  }) async {
    final endpoint = ApiEndpoints.notificationTemplateDetail(id);
    final payload = <String, dynamic>{
      'body': ?body,
      'active': ?active,
    };

    final response = await _client.patch(endpoint, data: payload);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to save SMS template (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return NotificationTemplateModel.fromJson(raw);
    }
    if (raw is Map) {
      return NotificationTemplateModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(
      message: 'Unexpected response format from PATCH $endpoint.',
    );
  }
}
