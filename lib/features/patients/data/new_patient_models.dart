import 'package:flutter/foundation.dart';

@immutable
class NewPatientScreenStrings {
  const NewPatientScreenStrings({
    required this.pageTitle,
    required this.requiredNote,
    required this.patientSectionTitle,
    required this.mobileLabel,
    required this.mobilePrefix,
    required this.mobileHint,
    required this.mobileRequiredError,
    required this.mobileInvalidError,
    required this.genderLabel,
    required this.maleLabel,
    required this.femaleLabel,
    required this.otherGenderLabel,
    required this.firstNameLabel,
    required this.firstNameHint,
    required this.firstNameRequiredError,
    required this.lastNameLabel,
    required this.lastNameHint,
    required this.ageModeLabel,
    required this.dobModeLabel,
    required this.ageLabel,
    required this.ageHint,
    required this.ageRequiredError,
    required this.ageRangeError,
    required this.dobLabel,
    required this.dobHint,
    required this.dobRequiredError,
    required this.contactSectionTitle,
    required this.alternatePhoneLabel,
    required this.alternatePhoneHint,
    required this.emailLabel,
    required this.emailHint,
    required this.emailInvalidError,
    required this.provinceLabel,
    required this.dropdownPlaceholder,
    required this.districtLabel,
    required this.districtHint,
    required this.districtRequiredError,
    required this.municipalityLabel,
    required this.municipalityHint,
    required this.wardLabel,
    required this.wardHint,
    required this.toleLabel,
    required this.toleHint,
    required this.emergencySectionTitle,
    required this.emergencyNameLabel,
    required this.emergencyNameHint,
    required this.emergencyRelationLabel,
    required this.emergencyRelationHint,
    required this.emergencyPhoneLabel,
    required this.emergencyPhoneHint,
    required this.clinicSectionTitle,
    required this.physiotherapistLabel,
    required this.referredFromLabel,
    required this.tagsLabel,
    required this.tagsHint,
    required this.tagsHelperText,
    required this.otherDetailsTitle,
    required this.occupationLabel,
    required this.occupationHint,
    required this.citizenshipLabel,
    required this.citizenshipHint,
    required this.bloodGroupLabel,
    required this.maritalStatusLabel,
    required this.notesLabel,
    required this.notesHint,
    required this.consentSectionTitle,
    required this.consentTreatmentLabel,
    required this.consentShareProgressLabel,
    required this.consentMarketingLabel,
    required this.registerPatientLabel,
    this.savingMessage,
  });

  final String pageTitle;
  final String requiredNote;
  final String patientSectionTitle;
  final String mobileLabel;
  final String mobilePrefix;
  final String mobileHint;
  final String mobileRequiredError;
  final String mobileInvalidError;
  final String genderLabel;
  final String maleLabel;
  final String femaleLabel;
  final String otherGenderLabel;
  final String firstNameLabel;
  final String firstNameHint;
  final String firstNameRequiredError;
  final String lastNameLabel;
  final String lastNameHint;
  final String ageModeLabel;
  final String dobModeLabel;
  final String ageLabel;
  final String ageHint;
  final String ageRequiredError;
  final String ageRangeError;
  final String dobLabel;
  final String dobHint;
  final String dobRequiredError;
  final String contactSectionTitle;
  final String alternatePhoneLabel;
  final String alternatePhoneHint;
  final String emailLabel;
  final String emailHint;
  final String emailInvalidError;
  final String provinceLabel;
  final String dropdownPlaceholder;
  final String districtLabel;
  final String districtHint;
  final String districtRequiredError;
  final String municipalityLabel;
  final String municipalityHint;
  final String wardLabel;
  final String wardHint;
  final String toleLabel;
  final String toleHint;
  final String emergencySectionTitle;
  final String emergencyNameLabel;
  final String emergencyNameHint;
  final String emergencyRelationLabel;
  final String emergencyRelationHint;
  final String emergencyPhoneLabel;
  final String emergencyPhoneHint;
  final String clinicSectionTitle;
  final String physiotherapistLabel;
  final String referredFromLabel;
  final String tagsLabel;
  final String tagsHint;
  final String tagsHelperText;
  final String otherDetailsTitle;
  final String occupationLabel;
  final String occupationHint;
  final String citizenshipLabel;
  final String citizenshipHint;
  final String bloodGroupLabel;
  final String maritalStatusLabel;
  final String notesLabel;
  final String notesHint;
  final String consentSectionTitle;
  final String consentTreatmentLabel;
  final String consentShareProgressLabel;
  final String consentMarketingLabel;
  final String registerPatientLabel;
  final String? savingMessage;
}

@immutable
class NewPatientFormData {
  const NewPatientFormData({
    required this.mobile,
    required this.genderId,
    required this.firstName,
    required this.district,
    this.lastName = '',
    this.useDateOfBirth = false,
    this.age,
    this.dateOfBirth,
    this.alternatePhone = '',
    this.email = '',
    this.province,
    this.municipality = '',
    this.ward = '',
    this.tole = '',
    this.emergencyName = '',
    this.emergencyRelation = '',
    this.emergencyPhone = '',
    this.physiotherapistId,
    this.referredFrom,
    this.tags = '',
    this.occupation = '',
    this.citizenshipNumber = '',
    this.bloodGroup,
    this.maritalStatus,
    this.notes = '',
    this.consentTreatment = true,
    this.consentShareProgress = false,
    this.consentMarketing = false,
  });

  final String mobile;
  final String genderId;
  final String firstName;
  final String lastName;
  final bool useDateOfBirth;
  final int? age;
  final String? dateOfBirth;
  final String alternatePhone;
  final String email;
  final String? province;
  final String district;
  final String municipality;
  final String ward;
  final String tole;
  final String emergencyName;
  final String emergencyRelation;
  final String emergencyPhone;
  final String? physiotherapistId;
  final String? referredFrom;
  final String tags;
  final String occupation;
  final String citizenshipNumber;
  final String? bloodGroup;
  final String? maritalStatus;
  final String notes;
  final bool consentTreatment;
  final bool consentShareProgress;
  final bool consentMarketing;

  String get fullName => lastName.trim().isEmpty
      ? firstName.trim()
      : '$firstName $lastName'.trim();
}
