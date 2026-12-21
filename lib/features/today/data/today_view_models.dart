import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// Localized UI copy passed into [TodayPage] so zero user-facing strings are
@immutable
class TodayScreenStrings {
  const TodayScreenStrings({
    required this.clinicTitle,
    required this.queueSectionTitle,
    required this.searchHint,
    required this.kpiAppointmentsTitle,
    required this.kpiNewPatientsTitle,
    required this.kpiCollectedTitle,
    required this.kpiPendingDuesTitle,
    required this.currencySymbol,
    required this.primaryLanguageLabel,
    required this.secondaryLanguageLabel,
    required this.emptyTitle,
    required this.errorTitle,
    this.branchSelectorSemanticLabel,
    this.notificationsTooltip,
    this.profileSemanticLabel,
    this.clearSearchTooltip,
    this.emptyMessage,
    this.emptyActionLabel,
    this.errorMessage,
    this.errorRetryLabel,
  });

  final String clinicTitle;
  final String queueSectionTitle;
  final String searchHint;
  final String kpiAppointmentsTitle;
  final String kpiNewPatientsTitle;
  final String kpiCollectedTitle;
  final String kpiPendingDuesTitle;
  final String currencySymbol;
  final String primaryLanguageLabel;
  final String secondaryLanguageLabel;
  final String emptyTitle;
  final String errorTitle;
  final String? branchSelectorSemanticLabel;
  final String? notificationsTooltip;
  final String? profileSemanticLabel;
  final String? clearSearchTooltip;
  final String? emptyMessage;
  final String? emptyActionLabel;
  final String? errorMessage;
  final String? errorRetryLabel;
}

/// Summary metrics rendered in the 2x2 KPI grid on the Today screen.
@immutable
class TodayKpiSummary {
  const TodayKpiSummary({
    required this.appointmentsCountText,
    required this.appointmentsSubtext,
    required this.newPatientsCountText,
    required this.newPatientsSubtext,
    required this.collectedAmount,
    required this.collectedSubtext,
    required this.pendingDuesAmount,
    required this.pendingDuesSubtext,
    this.isNewPatientsPositive = true,
  });

  final String appointmentsCountText;
  final String appointmentsSubtext;
  final String newPatientsCountText;
  final String newPatientsSubtext;
  final num collectedAmount;
  final String collectedSubtext;
  final num pendingDuesAmount;
  final String pendingDuesSubtext;
  final bool isNewPatientsPositive;
}

/// Filter chip descriptor for the Today appointment queue.
@immutable
class TodayFilterOption {
  const TodayFilterOption({required this.id, required this.label});
  final String id;
  final String label;
}

/// Appointment item rendered inside a doctor's queue section.
@immutable
class TodayQueueItem {
  const TodayQueueItem({
    required this.id,
    required this.timeLabel,
    required this.patientCode,
    required this.statusLabel,
    required this.statusTone,
    required this.patientName,
    required this.ageGenderLabel,
    required this.conditionLabel,
    required this.sessionProgressLabel,
    this.statusIcon,
    this.secondaryActionLabel,
    this.primaryActionLabel,
    this.isSecondaryActionEnabled = true,
    this.isPrimaryActionEnabled = true,
  });

  final String id;
  final String timeLabel;
  final String patientCode;
  final String statusLabel;
  final StatusTone statusTone;
  final IconData? statusIcon;
  final String patientName;
  final String ageGenderLabel;
  final String conditionLabel;
  final String sessionProgressLabel;
  final String? secondaryActionLabel;
  final String? primaryActionLabel;
  final bool isSecondaryActionEnabled;
  final bool isPrimaryActionEnabled;
}

/// Group of appointments assigned to a single physiotherapist/cabin.
@immutable
class TodayDoctorQueueGroup {
  const TodayDoctorQueueGroup({
    required this.id,
    required this.headerLabel,
    required this.items,
  });

  final String id;
  final String headerLabel;
  final List<TodayQueueItem> items;
}
