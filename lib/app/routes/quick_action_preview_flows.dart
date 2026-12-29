import 'package:flutter/material.dart';

import '../../core/widgets/widgets.dart';
import '../../features/appointments/data/book_slot_models.dart';
import '../../features/appointments/pages/book_slot_host_page.dart';
import '../../features/patients/data/new_patient_models.dart';
import '../../features/patients/pages/new_patient_page.dart';

/// Temporary preview navigation flows for New Patient and Book Slot launched
/// from `QuickActionsSheet` until BLoC routing is connected.
abstract final class QuickActionPreviewFlows {
  static const _newPatientStrings = NewPatientScreenStrings(
    pageTitle: 'New patient',
    requiredNote: 'Fields marked * are required.',
    patientSectionTitle: 'Patient',
    mobileLabel: 'Mobile',
    mobilePrefix: '+977',
    mobileHint: '98XXXXXXXX',
    mobileRequiredError: 'Please enter mobile number',
    mobileInvalidError: 'Enter a valid 10-digit mobile number starting with 9',
    genderLabel: 'Gender',
    maleLabel: 'Male',
    femaleLabel: 'Female',
    otherGenderLabel: 'Other',
    firstNameLabel: 'First name',
    firstNameHint: 'First name',
    firstNameRequiredError: 'Please enter first name',
    lastNameLabel: 'Last name',
    lastNameHint: 'Last name',
    ageModeLabel: 'Age',
    dobModeLabel: 'Date of birth',
    ageLabel: 'Age in years',
    ageHint: 'Years',
    ageRequiredError: 'Please enter age',
    ageRangeError: 'Enter an age between 0 and 120',
    dobLabel: 'Date of birth',
    dobHint: 'Select date of birth',
    dobRequiredError: 'Please select date of birth',
    contactSectionTitle: 'Contact & address',
    alternatePhoneLabel: 'Alternate phone',
    alternatePhoneHint: '98XXXXXXXX',
    emailLabel: 'Email',
    emailHint: 'name@email.com',
    emailInvalidError: 'Please enter a valid email address',
    provinceLabel: 'Province',
    dropdownPlaceholder: '—',
    districtLabel: 'District',
    districtHint: 'District',
    districtRequiredError: 'Please enter district',
    municipalityLabel: 'Municipality',
    municipalityHint: 'Municipality',
    wardLabel: 'Ward',
    wardHint: 'Ward',
    toleLabel: 'Tole',
    toleHint: 'Tole',
    emergencySectionTitle: 'Emergency contact',
    emergencyNameLabel: 'Name',
    emergencyNameHint: 'Full name',
    emergencyRelationLabel: 'Relation',
    emergencyRelationHint: 'e.g. Spouse, Parent',
    emergencyPhoneLabel: 'Phone',
    emergencyPhoneHint: '98XXXXXXXX',
    clinicSectionTitle: 'Clinic',
    physiotherapistLabel: 'Physiotherapist',
    referredFromLabel: 'Referred from',
    tagsLabel: 'Tags',
    tagsHint: 'post-op, sports',
    tagsHelperText: 'Comma separated, e.g. post-op, sports',
    otherDetailsTitle: 'Other details',
    occupationLabel: 'Occupation',
    occupationHint: 'Occupation',
    citizenshipLabel: 'Citizenship / NID no.',
    citizenshipHint: 'Citizenship / NID no.',
    bloodGroupLabel: 'Blood group',
    maritalStatusLabel: 'Marital status',
    notesLabel: 'Notes',
    notesHint: 'Notes',
    consentSectionTitle: 'Consent',
    consentTreatmentLabel: 'Agrees to assessment and treatment',
    consentShareProgressLabel:
        'Progress may be shared with the referring doctor',
    consentMarketingLabel: 'May receive offers, greetings and news',
    registerPatientLabel: 'Register patient',
    savingMessage: 'Saving patient...',
  );

  static const _provinceOptions = <AppDropdownOption<String>>[
    AppDropdownOption<String>(value: 'koshi', label: 'Koshi'),
    AppDropdownOption<String>(value: 'madhesh', label: 'Madhesh'),
    AppDropdownOption<String>(value: 'bagmati', label: 'Bagmati'),
    AppDropdownOption<String>(value: 'gandaki', label: 'Gandaki'),
    AppDropdownOption<String>(value: 'lumbini', label: 'Lumbini'),
    AppDropdownOption<String>(value: 'karnali', label: 'Karnali'),
    AppDropdownOption<String>(value: 'sudurpashchim', label: 'Sudurpashchim'),
  ];

  static const _referralSourceOptions = <AppDropdownOption<String>>[
    AppDropdownOption<String>(value: 'self', label: 'Self / walk-in'),
    AppDropdownOption<String>(value: 'doctor', label: 'Doctor referral'),
    AppDropdownOption<String>(value: 'website', label: 'Website'),
    AppDropdownOption<String>(value: 'social', label: 'Social media'),
  ];

  static const _bloodGroupOptions = <AppDropdownOption<String>>[
    AppDropdownOption<String>(value: 'A+', label: 'A+'),
    AppDropdownOption<String>(value: 'A-', label: 'A-'),
    AppDropdownOption<String>(value: 'B+', label: 'B+'),
    AppDropdownOption<String>(value: 'B-', label: 'B-'),
    AppDropdownOption<String>(value: 'AB+', label: 'AB+'),
    AppDropdownOption<String>(value: 'AB-', label: 'AB-'),
    AppDropdownOption<String>(value: 'O+', label: 'O+'),
    AppDropdownOption<String>(value: 'O-', label: 'O-'),
  ];

  static const _maritalStatusOptions = <AppDropdownOption<String>>[
    AppDropdownOption<String>(value: 'single', label: 'Single'),
    AppDropdownOption<String>(value: 'married', label: 'Married'),
    AppDropdownOption<String>(value: 'other', label: 'Other'),
  ];

  /// Opens [NewPatientPage], then smoothly replaces it with [BookSlotHostPage]
  /// when saved so there is no flash of the previous tab.
  static Future<void> openNewPatient(BuildContext context) async {
    final summary = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (routeContext) => NewPatientPage(
          strings: _newPatientStrings,
          provinceOptions: _provinceOptions,
          referralSourceOptions: _referralSourceOptions,
          initialReferredFrom: 'self',
          bloodGroupOptions: _bloodGroupOptions,
          maritalStatusOptions: _maritalStatusOptions,
          onSaveAndBook: (data) {
            final newPatient = BookSlotPatientOption(
              id: 'pat_new',
              name: data.fullName,
              subtitle: 'New patient · ID assigned on save',
            );
            Navigator.of(routeContext).pushReplacement<String, String>(
              MaterialPageRoute<String>(
                builder: (_) =>
                    BookSlotHostPage(preselectedPatient: newPatient),
              ),
            );
          },
        ),
      ),
    );
    if (!context.mounted || summary == null) return;
    AppSnackbar.success(context, message: 'Booked: $summary');
  }

  /// Opens [BookSlotHostPage] with optional [preselectedPatient].
  static Future<void> openBookSlot(
    BuildContext context, {
    BookSlotPatientOption? preselectedPatient,
  }) async {
    final summary = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) =>
            BookSlotHostPage(preselectedPatient: preselectedPatient),
      ),
    );
    if (!context.mounted || summary == null) return;
    AppSnackbar.success(context, message: 'Booked: $summary');
  }
}
