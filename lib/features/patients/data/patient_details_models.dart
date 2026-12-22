import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// Localized UI copy passed into [PatientDetailsPage] so zero user-facing

@immutable
class PatientDetailsScreenStrings {
  const PatientDetailsScreenStrings({
    required this.pageTitle,
    required this.callLabel,
    required this.tabOverview,
    required this.tabSessions,
    required this.tabAssessments,
    required this.tabBilling,
    required this.todayVisitTitle,
    required this.bookNextSessionLabel,
    required this.emptyTabTitle,
    required this.errorTitle,
    this.moreTooltip,
    this.emptyTabMessage,
    this.errorRetryLabel,
  });

  final String pageTitle;
  final String callLabel;
  final String tabOverview;
  final String tabSessions;
  final String tabAssessments;
  final String tabBilling;
  final String todayVisitTitle;
  final String bookNextSessionLabel;
  final String emptyTabTitle;
  final String errorTitle;
  final String? moreTooltip;
  final String? emptyTabMessage;
  final String? errorRetryLabel;
}


@immutable
class PatientDetailsProfile {
  const PatientDetailsProfile({
    required this.id,
    required this.name,
    required this.patientCode,
    required this.ageGenderLabel,
    required this.statusLabel,
    required this.statusTone,
    this.statusIcon,
    this.avatarTone,
    this.imageUrl,
    this.phoneNumber,
  });

  final String id;
  final String name;
  final String patientCode;
  final String ageGenderLabel;
  final String statusLabel;
  final StatusTone statusTone;
  final IconData? statusIcon;
  final StatusTone? avatarTone;
  final String? imageUrl;
  final String? phoneNumber;
}

/// Active rehabilitation plan summary displayed on the Overview tab.
@immutable
class PatientRehabPlan {
  const PatientRehabPlan({
    required this.statusLabel,
    required this.conditionLabel,
    required this.sessionProgressLabel,
    required this.progressValue,
    required this.clinicianLabel,
    this.statusTone = StatusTone.info,
  });

  final String statusLabel;
  final String conditionLabel;
  final String sessionProgressLabel;
  final double progressValue;
  final String clinicianLabel;
  final StatusTone statusTone;
}

/// Today's scheduled visit summary displayed on the Overview tab.
@immutable
class PatientTodayVisit {
  const PatientTodayVisit({
    required this.timeLabel,
    required this.statusLabel,
    required this.statusTone,
    this.statusIcon,
    this.secondaryActionLabel,
    this.primaryActionLabel,
    this.isSecondaryActionEnabled = true,
    this.isPrimaryActionEnabled = true,
  });

  final String timeLabel;
  final String statusLabel;
  final StatusTone statusTone;
  final IconData? statusIcon;
  final String? secondaryActionLabel;
  final String? primaryActionLabel;
  final bool isSecondaryActionEnabled;
  final bool isPrimaryActionEnabled;
}
