import '../../../app/theme/app_colors.dart';

String _str(dynamic value) => value is String ? value.trim() : '';

String? _nullableStr(dynamic value) {
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
  return null;
}

int _int(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}

int? _nullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

bool _bool(dynamic value) => value is bool ? value : false;

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const <String, dynamic>{};
}

class ReferralsResponseModel {
  const ReferralsResponseModel({
    required this.count,
    required this.results,
    this.next,
    this.previous,
  });

  factory ReferralsResponseModel.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];
    final items = rawResults is List
        ? rawResults
              .whereType<Map>()
              .map((item) => ReferralModel.fromJson(_asMap(item)))
              .toList(growable: false)
        : const <ReferralModel>[];

    return ReferralsResponseModel(
      count: _int(json['count']),
      next: _nullableStr(json['next']),
      previous: _nullableStr(json['previous']),
      results: items,
    );
  }

  final int count;
  final String? next;
  final String? previous;
  final List<ReferralModel> results;
}

class ReferralModel {
  const ReferralModel({
    required this.id,
    required this.code,
    required this.doctor,
    required this.doctorName,
    required this.source,
    required this.patientLabel,
    required this.patientName,
    required this.phone,
    required this.gender,
    required this.diagnosis,
    required this.notes,
    required this.precautions,
    required this.urgency,
    required this.urgencyLabel,
    required this.preferredBranchName,
    required this.preferredPhysioName,
    required this.status,
    required this.statusLabel,
    required this.statusChangedAt,
    required this.qrToken,
    required this.attachments,
    required this.dateBs,
    required this.unreadMessages,
    required this.createdAt,
    this.patient,
    this.age,
    this.preferredBranch,
    this.preferredPhysio,
  });

  factory ReferralModel.fromJson(Map<String, dynamic> json) {
    final rawAttachments = json['attachments'];
    return ReferralModel(
      id: _str(json['id']),
      code: _str(json['code']),
      doctor: _str(json['doctor']),
      doctorName: _str(json['doctor_name']),
      source: _str(json['source']),
      patient: _nullableStr(json['patient']),
      patientLabel: _str(json['patient_label']),
      patientName: _str(json['patient_name']),
      phone: _str(json['phone']),
      age: _nullableInt(json['age']),
      gender: _str(json['gender']),
      diagnosis: _str(json['diagnosis']),
      notes: _str(json['notes']),
      precautions: _str(json['precautions']),
      urgency: _str(json['urgency']),
      urgencyLabel: _str(json['urgency_label']),
      preferredBranch: _nullableStr(json['preferred_branch']),
      preferredBranchName: _str(json['preferred_branch_name']),
      preferredPhysio: _nullableStr(json['preferred_physio']),
      preferredPhysioName: _str(json['preferred_physio_name']),
      status: _str(json['status']),
      statusLabel: _str(json['status_label']),
      statusChangedAt: _str(json['status_changed_at']),
      qrToken: _str(json['qr_token']),
      attachments: rawAttachments is List
          ? List<Object?>.unmodifiable(rawAttachments)
          : const <Object?>[],
      dateBs: _str(json['date_bs']),
      unreadMessages: _int(json['unread_messages']),
      createdAt: _str(json['created_at']),
    );
  }

  final String id;
  final String code;
  final String doctor;
  final String doctorName;
  final String source;
  final String? patient;
  final String patientLabel;
  final String patientName;
  final String phone;
  final int? age;
  final String gender;
  final String diagnosis;
  final String notes;
  final String precautions;
  final String urgency;
  final String urgencyLabel;
  final String? preferredBranch;
  final String preferredBranchName;
  final String? preferredPhysio;
  final String preferredPhysioName;
  final String status;
  final String statusLabel;
  final String statusChangedAt;
  final String qrToken;
  final List<Object?> attachments;
  final String dateBs;
  final int unreadMessages;
  final String createdAt;

  String get displayStatus {
    if (statusLabel.isNotEmpty) return statusLabel;
    final normalized = status.trim().toLowerCase();
    if (normalized.isEmpty) return '';
    return normalized
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }

  StatusTone get statusTone => switch (status.trim().toLowerCase()) {
    'sent' => StatusTone.info,
    'booked' => StatusTone.warning,
    'in_treatment' => StatusTone.success,
    'discharged' || 'completed' => StatusTone.success,
    'dropped' || 'cancelled' => StatusTone.danger,
    _ => StatusTone.neutral,
  };
}

class ReferralDetailModel extends ReferralModel {
  const ReferralDetailModel({
    required super.id,
    required super.code,
    required super.doctor,
    required super.doctorName,
    required super.source,
    required super.patientLabel,
    required super.patientName,
    required super.phone,
    required super.gender,
    required super.diagnosis,
    required super.notes,
    required super.precautions,
    required super.urgency,
    required super.urgencyLabel,
    required super.preferredBranchName,
    required super.preferredPhysioName,
    required super.status,
    required super.statusLabel,
    required super.statusChangedAt,
    required super.qrToken,
    required super.attachments,
    required super.dateBs,
    required super.unreadMessages,
    required super.createdAt,
    required this.updates,
    required this.shared,
    super.patient,
    super.age,
    super.preferredBranch,
    super.preferredPhysio,
  });

  factory ReferralDetailModel.fromJson(Map<String, dynamic> json) {
    final base = ReferralModel.fromJson(json);
    final rawUpdates = json['updates'];
    return ReferralDetailModel(
      id: base.id,
      code: base.code,
      doctor: base.doctor,
      doctorName: base.doctorName,
      source: base.source,
      patient: base.patient,
      patientLabel: base.patientLabel,
      patientName: base.patientName,
      phone: base.phone,
      age: base.age,
      gender: base.gender,
      diagnosis: base.diagnosis,
      notes: base.notes,
      precautions: base.precautions,
      urgency: base.urgency,
      urgencyLabel: base.urgencyLabel,
      preferredBranch: base.preferredBranch,
      preferredBranchName: base.preferredBranchName,
      preferredPhysio: base.preferredPhysio,
      preferredPhysioName: base.preferredPhysioName,
      status: base.status,
      statusLabel: base.statusLabel,
      statusChangedAt: base.statusChangedAt,
      qrToken: base.qrToken,
      attachments: base.attachments,
      dateBs: base.dateBs,
      unreadMessages: base.unreadMessages,
      createdAt: base.createdAt,
      updates: rawUpdates is List
          ? List<Object?>.unmodifiable(rawUpdates)
          : const <Object?>[],
      shared: _bool(json['shared']),
    );
  }

  final List<Object?> updates;
  final bool shared;
}

class DoctorChoiceModel {
  const DoctorChoiceModel({
    required this.id,
    required this.name,
    required this.specialty,
    required this.hospital,
    required this.nmcNumber,
    required this.status,
  });

  factory DoctorChoiceModel.fromJson(Map<String, dynamic> json) {
    return DoctorChoiceModel(
      id: _str(json['id']),
      name: _str(json['name']),
      specialty: _str(json['specialty']),
      hospital: _str(json['hospital']),
      nmcNumber: _str(json['nmc_number']),
      status: _str(json['status']),
    );
  }

  final String id;
  final String name;
  final String specialty;
  final String hospital;
  final String nmcNumber;
  final String status;
}

num _num(dynamic value) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value.trim()) ?? 0;
  return 0;
}

class ReferralDoctorModel {
  const ReferralDoctorModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.nmcNumber,
    required this.specialty,
    required this.qualification,
    required this.hospital,
    required this.status,
    required this.statusLabel,
    required this.notifyEmail,
    required this.notifySms,
    required this.notes,
    required this.hasLogin,
    required this.createdAt,
    this.referrals,
    this.visited,
    this.revenue,
    this.lastReferral,
  });

  factory ReferralDoctorModel.fromJson(Map<String, dynamic> json) {
    return ReferralDoctorModel(
      id: _str(json['id']),
      name: _str(json['name']),
      phone: _str(json['phone']),
      email: _str(json['email']),
      nmcNumber: _str(json['nmc_number']),
      specialty: _str(json['specialty']),
      qualification: _str(json['qualification']),
      hospital: _str(json['hospital']),
      status: _str(json['status']),
      statusLabel: _str(json['status_label']),
      notifyEmail: _bool(json['notify_email']),
      notifySms: _bool(json['notify_sms']),
      notes: _str(json['notes']),
      hasLogin: _bool(json['has_login']),
      createdAt: _str(json['created_at']),
      referrals: json.containsKey('referrals') ? _int(json['referrals']) : null,
      visited: json.containsKey('visited') ? _int(json['visited']) : null,
      revenue: json.containsKey('revenue') ? _num(json['revenue']) : null,
      lastReferral: _nullableStr(json['last_referral']),
    );
  }

  final String id;
  final String name;
  final String phone;
  final String email;
  final String nmcNumber;
  final String specialty;
  final String qualification;
  final String hospital;
  final String status;
  final String statusLabel;
  final bool notifyEmail;
  final bool notifySms;
  final String notes;
  final bool hasLogin;
  final String createdAt;
  final int? referrals;
  final int? visited;
  final num? revenue;
  final String? lastReferral;

  bool get isDisabled => status.trim().toLowerCase() == 'disabled';

  String get displayStatus {
    if (statusLabel.isNotEmpty) return statusLabel;
    final normalized = status.trim().toLowerCase();
    if (normalized.isEmpty) return '';
    return normalized
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }

  StatusTone get statusTone => switch (status.trim().toLowerCase()) {
    'active' => StatusTone.success,
    'disabled' => StatusTone.danger,
    'unlinked' => StatusTone.neutral,
    _ => StatusTone.neutral,
  };
}

class ReferralDoctorPortalResultModel extends ReferralDoctorModel {
  const ReferralDoctorPortalResultModel({
    required super.id,
    required super.name,
    required super.phone,
    required super.email,
    required super.nmcNumber,
    required super.specialty,
    required super.qualification,
    required super.hospital,
    required super.status,
    required super.statusLabel,
    required super.notifyEmail,
    required super.notifySms,
    required super.notes,
    required super.hasLogin,
    required super.createdAt,
    required this.keptOwnPassword,
    super.referrals,
    super.visited,
    super.revenue,
    super.lastReferral,
  });

  factory ReferralDoctorPortalResultModel.fromJson(Map<String, dynamic> json) {
    final base = ReferralDoctorModel.fromJson(json);
    return ReferralDoctorPortalResultModel(
      id: base.id,
      name: base.name,
      phone: base.phone,
      email: base.email,
      nmcNumber: base.nmcNumber,
      specialty: base.specialty,
      qualification: base.qualification,
      hospital: base.hospital,
      status: base.status,
      statusLabel: base.statusLabel,
      notifyEmail: base.notifyEmail,
      notifySms: base.notifySms,
      notes: base.notes,
      hasLogin: base.hasLogin,
      createdAt: base.createdAt,
      referrals: base.referrals,
      visited: base.visited,
      revenue: base.revenue,
      lastReferral: base.lastReferral,
      keptOwnPassword: _bool(json['kept_own_password']),
    );
  }

  final bool keptOwnPassword;
}

class DoctorGreetingResultModel {
  const DoctorGreetingResultModel({
    required this.recipients,
    required this.names,
    required this.preview,
    required this.sent,
    this.lastSent,
  });

  factory DoctorGreetingResultModel.fromJson(Map<String, dynamic> json) {
    final rawNames = json['names'];
    return DoctorGreetingResultModel(
      recipients: _int(json['recipients']),
      names: rawNames is List
          ? rawNames
                .map((item) => item.toString().trim())
                .where((item) => item.isNotEmpty)
                .toList(growable: false)
          : const <String>[],
      preview: _str(json['preview']),
      lastSent: _nullableStr(json['last_sent']),
      sent: _int(json['sent']),
    );
  }

  final int recipients;
  final List<String> names;
  final String preview;
  final String? lastSent;
  final int sent;
}

class ReferralReportRowModel {
  const ReferralReportRowModel({
    required this.doctor,
    required this.name,
    required this.hospital,
    required this.referred,
    required this.came,
    required this.discharged,
    required this.dropped,
    required this.waiting,
    required this.revenue,
  });

  factory ReferralReportRowModel.fromJson(Map<String, dynamic> json) {
    return ReferralReportRowModel(
      doctor: _str(json['doctor']),
      name: _str(json['name']),
      hospital: _str(json['hospital']),
      referred: _int(json['referred']),
      came: _int(json['came']),
      discharged: _int(json['discharged']),
      dropped: _int(json['dropped']),
      waiting: _int(json['waiting']),
      revenue: _num(json['revenue']),
    );
  }

  final String doctor;
  final String name;
  final String hospital;
  final int referred;
  final int came;
  final int discharged;
  final int dropped;
  final int waiting;
  final num revenue;
}

class ReferralReportModel {
  const ReferralReportModel({
    required this.year,
    required this.month,
    required this.monthName,
    required this.from,
    required this.to,
    required this.rows,
    required this.total,
    required this.revenueTotal,
  });

  factory ReferralReportModel.fromJson(Map<String, dynamic> json) {
    final rawRows = json['rows'];
    return ReferralReportModel(
      year: _int(json['year']),
      month: _int(json['month']),
      monthName: _str(json['month_name']),
      from: _str(json['from']),
      to: _str(json['to']),
      rows: rawRows is List
          ? rawRows
                .whereType<Map>()
                .map((item) => ReferralReportRowModel.fromJson(_asMap(item)))
                .toList(growable: false)
          : const <ReferralReportRowModel>[],
      total: _int(json['total']),
      revenueTotal: _num(json['revenue_total']),
    );
  }

  final int year;
  final int month;
  final String monthName;
  final String from;
  final String to;
  final List<ReferralReportRowModel> rows;
  final int total;
  final num revenueTotal;
}

class ReferralSettingsModel {
  const ReferralSettingsModel({
    required this.shareDiagnosis,
    required this.sharePlan,
    required this.shareProgress,
    required this.shareAttendance,
    required this.shareDischarge,
    required this.progressEvery,
    required this.dropAfterDays,
    required this.smsDoctors,
    required this.smsLanguage,
    required this.monthlyEmail,
  });

  factory ReferralSettingsModel.fromJson(Map<String, dynamic> json) {
    return ReferralSettingsModel(
      shareDiagnosis: _bool(json['share_diagnosis']),
      sharePlan: _bool(json['share_plan']),
      shareProgress: _bool(json['share_progress']),
      shareAttendance: _bool(json['share_attendance']),
      shareDischarge: _bool(json['share_discharge']),
      progressEvery: _int(json['progress_every']),
      dropAfterDays: _int(json['drop_after_days']),
      smsDoctors: _bool(json['sms_doctors']),
      smsLanguage: _str(json['sms_language']),
      monthlyEmail: _bool(json['monthly_email']),
    );
  }

  final bool shareDiagnosis;
  final bool sharePlan;
  final bool shareProgress;
  final bool shareAttendance;
  final bool shareDischarge;
  final int progressEvery;
  final int dropAfterDays;
  final bool smsDoctors;
  final String smsLanguage;
  final bool monthlyEmail;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'share_diagnosis': shareDiagnosis,
    'share_plan': sharePlan,
    'share_progress': shareProgress,
    'share_attendance': shareAttendance,
    'share_discharge': shareDischarge,
    'progress_every': progressEvery,
    'drop_after_days': dropAfterDays,
    'sms_doctors': smsDoctors,
    'sms_language': smsLanguage,
    'monthly_email': monthlyEmail,
  };
}

class NotificationTemplateModel {
  const NotificationTemplateModel({
    required this.id,
    required this.key,
    required this.label,
    required this.channel,
    required this.lang,
    required this.body,
    required this.active,
    required this.variables,
  });

  factory NotificationTemplateModel.fromJson(Map<String, dynamic> json) {
    final rawVars = json['variables'];
    return NotificationTemplateModel(
      id: _str(json['id']),
      key: _str(json['key']),
      label: _str(json['label']),
      channel: _str(json['channel']),
      lang: _str(json['lang']),
      body: _str(json['body']),
      active: _bool(json['active']),
      variables: rawVars is List
          ? rawVars
                .map((item) => item.toString().trim())
                .where((item) => item.isNotEmpty)
                .toList(growable: false)
          : const <String>[],
    );
  }

  final String id;
  final String key;
  final String label;
  final String channel;
  final String lang;
  final String body;
  final bool active;
  final List<String> variables;
}
