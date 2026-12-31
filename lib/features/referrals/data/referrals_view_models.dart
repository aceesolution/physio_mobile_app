import 'package:flutter/foundation.dart';

import '../../../app/theme/app_colors.dart';

/// Top-level tabs shown on `ReferralsPage`.
enum ReferralsTab { referrals, doctors, topReferrers, sharing }

/// Descriptor for a status filter chip on the Referrals list tab.
@immutable
class ReferralFilterOption {
  const ReferralFilterOption({required this.id, required this.label});

  final String id;
  final String label;
}

/// View model representing a single patient referral record.
@immutable
class ReferralListItem {
  const ReferralListItem({
    required this.id,
    required this.patientName,
    this.code = '',
    this.phone = '',
    this.doctorName = '',
    this.diagnosis = '',
    this.statusLabel = '',
    this.statusTone = StatusTone.neutral,
    this.dateLabel = '',
    this.unreadCount = 0,
  });

  final String id;
  final String patientName;
  final String code;
  final String phone;
  final String doctorName;
  final String diagnosis;
  final String statusLabel;
  final StatusTone statusTone;
  final String dateLabel;
  final int unreadCount;
}

/// View model representing a referring doctor.
@immutable
class ReferralDoctorItem {
  const ReferralDoctorItem({
    required this.id,
    required this.name,
    this.nmcNumber = '',
    this.email = '',
    this.phone = '',
    this.specialty = '',
    this.hospital = '',
    this.hasPortalAccess = false,
    this.statusLabel = '',
    this.statusTone = StatusTone.neutral,
    this.referralsCount,
    this.visitedCount,
    this.revenueAmount,
  });

  final String id;
  final String name;
  final String nmcNumber;
  final String email;
  final String phone;
  final String specialty;
  final String hospital;
  final bool hasPortalAccess;
  final String statusLabel;
  final StatusTone statusTone;
  final int? referralsCount;
  final int? visitedCount;
  final num? revenueAmount;
}

/// View model representing a ranked entry on the Top referrers tab.
@immutable
class TopReferrerItem {
  const TopReferrerItem({
    required this.id,
    required this.doctorName,
    required this.referralsCount,
    required this.cameCount,
    required this.collectedAmount,
    this.hospital = '',
    this.specialty = '',
    this.waitingCount,
    this.dischargedCount,
    this.droppedCount,
  });

  final String id;
  final String doctorName;
  final String hospital;
  final String specialty;
  final int referralsCount;
  final int cameCount;
  final num collectedAmount;
  final int? waitingCount;
  final int? dischargedCount;
  final int? droppedCount;
}

/// Settings bundle for the Sharing tab ("What referring doctors see" & SMS).
@immutable
class ReferralSharingSettings {
  const ReferralSharingSettings({
    this.shareDiagnosis = false,
    this.shareTreatmentPlan = false,
    this.shareProgressCharts = false,
    this.shareAttendance = false,
    this.shareDischargeSummary = false,
    this.emailMonthlySummary = false,
    this.progressReportEverySessions,
    this.markDroppedAfterDays,
    this.sendSmsToDoctors = false,
    this.smsLanguageId,
  });

  final bool shareDiagnosis;
  final bool shareTreatmentPlan;
  final bool shareProgressCharts;
  final bool shareAttendance;
  final bool shareDischargeSummary;
  final bool emailMonthlySummary;
  final int? progressReportEverySessions;
  final int? markDroppedAfterDays;
  final bool sendSmsToDoctors;
  final String? smsLanguageId;

  ReferralSharingSettings copyWith({
    bool? shareDiagnosis,
    bool? shareTreatmentPlan,
    bool? shareProgressCharts,
    bool? shareAttendance,
    bool? shareDischargeSummary,
    bool? emailMonthlySummary,
    int? progressReportEverySessions,
    int? markDroppedAfterDays,
    bool? sendSmsToDoctors,
    String? smsLanguageId,
  }) {
    return ReferralSharingSettings(
      shareDiagnosis: shareDiagnosis ?? this.shareDiagnosis,
      shareTreatmentPlan: shareTreatmentPlan ?? this.shareTreatmentPlan,
      shareProgressCharts: shareProgressCharts ?? this.shareProgressCharts,
      shareAttendance: shareAttendance ?? this.shareAttendance,
      shareDischargeSummary:
          shareDischargeSummary ?? this.shareDischargeSummary,
      emailMonthlySummary: emailMonthlySummary ?? this.emailMonthlySummary,
      progressReportEverySessions:
          progressReportEverySessions ?? this.progressReportEverySessions,
      markDroppedAfterDays: markDroppedAfterDays ?? this.markDroppedAfterDays,
      sendSmsToDoctors: sendSmsToDoctors ?? this.sendSmsToDoctors,
      smsLanguageId: smsLanguageId ?? this.smsLanguageId,
    );
  }
}

/// Language-specific wording entry inside a [ReferralSmsTemplateGroup].
@immutable
class ReferralSmsTemplateVariant {
  const ReferralSmsTemplateVariant({
    required this.id,
    required this.languageLabel,
    required this.body,
    this.enabled = false,
    this.creditsHelperText = '',
  });

  final String id;
  final String languageLabel;
  final String body;
  final bool enabled;
  final String creditsHelperText;
}

/// Editable SMS template group (e.g. red flag, festival greeting, portal invite).
@immutable
class ReferralSmsTemplateGroup {
  const ReferralSmsTemplateGroup({
    required this.id,
    required this.title,
    required this.variants,
    this.tokensHint = '',
  });

  final String id;
  final String title;
  final String tokensHint;
  final List<ReferralSmsTemplateVariant> variants;
}

/// Payload emitted when submitting a single SMS template variant.
@immutable
class ReferralSmsTemplateSavePayload {
  const ReferralSmsTemplateSavePayload({
    required this.groupId,
    required this.variantId,
    required this.body,
    required this.enabled,
  });

  final String groupId;
  final String variantId;
  final String body;
  final bool enabled;
}

/// Form payload emitted by `AddReferralSheet`.
@immutable
class AddReferralFormData {
  const AddReferralFormData({
    required this.patientName,
    this.doctorId,
    this.mobile = '',
    this.age,
    this.gender,
    this.diagnosis = '',
    this.precautions = '',
    this.notes = '',
  });

  final String? doctorId;
  final String patientName;
  final String mobile;
  final int? age;
  final String? gender;
  final String diagnosis;
  final String precautions;
  final String notes;
}

/// Form payload emitted by `CreateDoctorPortalSheet`.
@immutable
class CreateDoctorPortalFormData {
  const CreateDoctorPortalFormData({
    required this.name,
    required this.email,
    required this.password,
    this.nmcNumber = '',
    this.mobile = '',
    this.specialty = '',
    this.hospital = '',
  });

  final String name;
  final String nmcNumber;
  final String email;
  final String mobile;
  final String specialty;
  final String hospital;
  final String password;
}
