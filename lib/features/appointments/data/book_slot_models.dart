import 'package:flutter/foundation.dart';

import '../../../app/theme/app_colors.dart';

/// Localized UI copy passed into [BookSlotPage] so zero user-facing strings

@immutable
class BookSlotScreenStrings {
  const BookSlotScreenStrings({
    required this.pageTitle,
    required this.pageSubtitle,
    required this.patientSectionTitle,
    required this.patientSearchHint,
    required this.physioSectionTitle,
    required this.dateSectionTitle,
    required this.timeSectionTitle,
    required this.confirmBookingLabel,
    required this.emptyPatientsTitle,
    required this.emptySlotsTitle,
    required this.errorTitle,
    this.clearSearchTooltip,
    this.emptySlotsMessage,
    this.errorRetryLabel,
    this.bookingMessage,
  });

  final String pageTitle;
  final String pageSubtitle;
  final String patientSectionTitle;
  final String patientSearchHint;
  final String physioSectionTitle;
  final String dateSectionTitle;
  final String timeSectionTitle;
  final String confirmBookingLabel;
  final String emptyPatientsTitle;
  final String emptySlotsTitle;
  final String errorTitle;
  final String? clearSearchTooltip;
  final String? emptySlotsMessage;
  final String? errorRetryLabel;
  final String? bookingMessage;
}

/// Patient option displayed in the Book Slot patient selector.
@immutable
class BookSlotPatientOption {
  const BookSlotPatientOption({
    required this.id,
    required this.name,
    required this.subtitle,
    this.avatarTone,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String subtitle;
  final StatusTone? avatarTone;
  final String? imageUrl;
}

/// Physiotherapist option rendered as a radio-selectable card.
@immutable
class BookSlotPhysioOption {
  const BookSlotPhysioOption({
    required this.id,
    required this.name,
    required this.subtitle,
    this.avatarTone,
    this.imageUrl,
    this.enabled = true,
  });

  final String id;
  final String name;
  final String subtitle;
  final StatusTone? avatarTone;
  final String? imageUrl;
  final bool enabled;
}

@immutable
class BookSlotTimeOption {
  const BookSlotTimeOption({
    required this.id,
    required this.label,
    this.isAvailable = true,
  });

  final String id;
  final String label;
  final bool isAvailable;
}
