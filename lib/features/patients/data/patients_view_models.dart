import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// Localized UI copy passed into [PatientsPage] so zero user-facing strings

@immutable
class PatientsScreenStrings {
  const PatientsScreenStrings({
    required this.clinicTitle,
    required this.pageTitle,
    required this.searchHint,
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
  final String pageTitle;
  final String searchHint;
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

/// Filter chip descriptor for the Patients directory.
@immutable
class PatientFilterOption {
  const PatientFilterOption({required this.id, required this.label});
  final String id;
  final String label;
}

/// Presentation model for a single row card in the Patients directory.
@immutable
class PatientListItem {
  const PatientListItem({
    required this.id,
    required this.name,
    required this.patientCode,
    required this.ageGenderLabel,
    required this.statusLabel,
    required this.statusTone,
    required this.conditionLabel,
    required this.progressLabel,
    this.progressValue = 0,
    this.isProgressHighlighted = false,
    this.statusIcon,
    this.avatarTone,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String patientCode;
  final String ageGenderLabel;
  final String statusLabel;
  final StatusTone statusTone;
  final IconData? statusIcon;
  final String conditionLabel;
  final String progressLabel;
  final double progressValue;
  final bool isProgressHighlighted;
  final StatusTone? avatarTone;
  final String? imageUrl;
}
