import 'package:flutter/foundation.dart';

/// Localized copy bundle passed into [NewPatientPage] so zero user-facing
@immutable
class NewPatientScreenStrings {

  const NewPatientScreenStrings({
    required this.pageTitle,
    required this.pageSubtitle,
    required this.basicDetailsTitle,
    required this.fullNameLabel,
    required this.fullNameHint,
    required this.fullNameRequiredError,
    required this.ageLabel,
    required this.ageHint,
    required this.ageRangeError,
    required this.genderLabel,
    required this.femaleLabel,
    required this.maleLabel,
    required this.otherGenderLabel,
    required this.phoneLabel,
    required this.phonePrefix,
    required this.phoneHint,
    required this.phoneInvalidError,
    required this.addressSectionTitle,
    required this.municipalityLabel,
    required this.municipalityHint,
    required this.reasonSectionTitle,
    required this.conditionLabel,
    required this.conditionHint,
    required this.cancelLabel,
    required this.saveAndBookLabel,
    this.savingMessage,
  });

  final String pageTitle;
  final String pageSubtitle;
  final String basicDetailsTitle;
  final String fullNameLabel;
  final String fullNameHint;
  final String fullNameRequiredError;
  final String ageLabel;
  final String ageHint;
  final String ageRangeError;
  final String genderLabel;
  final String femaleLabel;
  final String maleLabel;
  final String otherGenderLabel;
  final String phoneLabel;
  final String phonePrefix;
  final String phoneHint;
  final String phoneInvalidError;
  final String addressSectionTitle;
  final String municipalityLabel;
  final String municipalityHint;
  final String reasonSectionTitle;
  final String conditionLabel;
  final String conditionHint;
  final String cancelLabel;
  final String saveAndBookLabel;
  final String? savingMessage;
}


@immutable
class NewPatientFormData {
  const NewPatientFormData({
    required this.fullName,
    required this.genderId,
    this.age,
    this.phone = '',
    this.municipality = '',
    this.condition = '',
  });

  final String fullName;
  final String genderId;
  final int? age;
  final String phone;
  final String municipality;
  final String condition;
}
