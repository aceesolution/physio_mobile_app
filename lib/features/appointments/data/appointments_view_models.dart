import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';

@immutable
class AppointmentsScreenStrings {
  const AppointmentsScreenStrings({
    required this.clinicTitle,
    required this.pageTitle,
    required this.physioPickerTitle,
    required this.physioPickerHint,
    required this.emptyTitle,
    required this.errorTitle,
    this.branchSelectorSemanticLabel,
    this.notificationsTooltip,
    this.profileSemanticLabel,
    this.physioSearchHint,
    this.physioEmptyMessage,
    this.emptyMessage,
    this.emptyActionLabel,
    this.errorMessage,
    this.errorRetryLabel,
  });
  final String clinicTitle;
  final String pageTitle;
  final String physioPickerTitle;
  final String physioPickerHint;
  final String emptyTitle;
  final String errorTitle;
  final String? branchSelectorSemanticLabel;
  final String? notificationsTooltip;
  final String? profileSemanticLabel;
  final String? physioSearchHint;
  final String? physioEmptyMessage;
  final String? emptyMessage;
  final String? emptyActionLabel;
  final String? errorMessage;
  final String? errorRetryLabel;
}

@immutable
class AppointmentDayOption {
  const AppointmentDayOption({
    required this.id,
    required this.weekdayLabel,
    required this.bsDayLabel,
    required this.adDateLabel,
  });

  final String id;
  final String weekdayLabel;
  final String bsDayLabel;
  final String adDateLabel;
}

/// Status filter chip descriptor for the Appointments list.
@immutable
class AppointmentFilterOption {
  const AppointmentFilterOption({required this.id, required this.label});
  final String id;
  final String label;
}

/// Presentation model for a single appointment card.
@immutable
class AppointmentListItem {
  const AppointmentListItem({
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
    this.arrivalInfoLabel,
    this.secondaryActionLabel,
    this.secondaryActionVariant = AppButtonVariant.secondary,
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
  final String? arrivalInfoLabel;
  final String? secondaryActionLabel;
  final AppButtonVariant secondaryActionVariant;
  final String? primaryActionLabel;
  final bool isSecondaryActionEnabled;
  final bool isPrimaryActionEnabled;
}
