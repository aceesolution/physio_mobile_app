import 'package:flutter/material.dart';

import '../../core/widgets/widgets.dart';
import '../../features/appointments/data/appointments_view_models.dart';
import '../../features/appointments/data/book_slot_models.dart';
import '../../features/appointments/pages/book_slot_page.dart';
import '../../features/patients/data/new_patient_models.dart';
import '../../features/patients/pages/new_patient_page.dart';
import '../theme/theme.dart';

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

  static const _bookSlotStrings = BookSlotScreenStrings(
    pageTitle: 'Book Slot',
    pageSubtitle: 'Schedule visit',
    patientSectionTitle: 'Patient',
    patientSearchHint: 'Search patient by name, ID, or phone...',
    physioSectionTitle: 'Physiotherapist',
    dateSectionTitle: 'Date',
    timeSectionTitle: 'Time',
    confirmBookingLabel: 'Confirm Booking',
    emptyPatientsTitle: 'No matching patients',
    emptySlotsTitle: 'No slots available',
    emptySlotsMessage: 'Choose another date or physiotherapist.',
    errorTitle: 'Could not load slots',
    errorRetryLabel: 'Retry',
    clearSearchTooltip: 'Clear search',
    bookingMessage: 'Booking slot...',
  );

  static const _defaultPatients = <BookSlotPatientOption>[
    BookSlotPatientOption(
      id: 'pat_binod',
      name: 'Binod Poudel',
      subtitle: 'New patient · ID assigned on save',
    ),
    BookSlotPatientOption(
      id: 'pat_sita',
      name: 'Sita Sharma',
      subtitle: '83G-014 · 58 F',
    ),
    BookSlotPatientOption(
      id: 'pat_ram',
      name: 'Ram Bahadur Thapa',
      subtitle: '83G-009 · 44 M',
    ),
  ];

  static const _physios = <BookSlotPhysioOption>[
    BookSlotPhysioOption(
      id: 'dr_anish',
      name: 'Dr. Anish Joshi, PT',
      subtitle: 'Cabin 101',
    ),
    BookSlotPhysioOption(
      id: 'dr_prerana',
      name: 'Dr. Prerana Shakya, PT',
      subtitle: 'Senior Physiotherapist · Cabin 103',
      avatarTone: StatusTone.success,
    ),
  ];

  static const _days = <AppointmentDayOption>[
    AppointmentDayOption(
      id: '2026-11-06',
      weekdayLabel: 'Fri',
      bsDayLabel: '२०',
      adDateLabel: '6 Nov',
    ),
    AppointmentDayOption(
      id: '2026-11-07',
      weekdayLabel: 'Sat',
      bsDayLabel: '२१',
      adDateLabel: '7 Nov',
    ),
    AppointmentDayOption(
      id: '2026-11-08',
      weekdayLabel: 'Sun',
      bsDayLabel: '२२',
      adDateLabel: '8 Nov',
    ),
    AppointmentDayOption(
      id: '2026-11-09',
      weekdayLabel: 'Mon',
      bsDayLabel: '२३',
      adDateLabel: '9 Nov',
    ),
    AppointmentDayOption(
      id: '2026-11-10',
      weekdayLabel: 'Tue',
      bsDayLabel: '२४',
      adDateLabel: '10 Nov',
    ),
    AppointmentDayOption(
      id: '2026-11-11',
      weekdayLabel: 'Wed',
      bsDayLabel: '२५',
      adDateLabel: '11 Nov',
    ),
  ];

  static const _slots = <BookSlotTimeOption>[
    BookSlotTimeOption(id: '0900', label: '09:00 AM', isAvailable: false),
    BookSlotTimeOption(id: '1000', label: '10:00 AM', isAvailable: false),
    BookSlotTimeOption(id: '1100', label: '11:00 AM', isAvailable: false),
    BookSlotTimeOption(id: '1200', label: '12:00 PM', isAvailable: false),
    BookSlotTimeOption(id: '1300', label: '01:00 PM', isAvailable: true),
    BookSlotTimeOption(id: '1400', label: '02:00 PM', isAvailable: true),
    BookSlotTimeOption(id: '1500', label: '03:00 PM', isAvailable: true),
    BookSlotTimeOption(id: '1600', label: '04:00 PM', isAvailable: true),
    BookSlotTimeOption(id: '1700', label: '05:00 PM', isAvailable: true),
  ];

  /// Opens [NewPatientPage], then smoothly replaces it with [BookSlotPage]
  /// when saved so there is no flash of the previous tab.
  static Future<void> openNewPatient(BuildContext context) async {
    final summary = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (routeContext) => NewPatientPage(
          strings: _newPatientStrings,
          provinceOptions: _provinceOptions,
          physiotherapistOptions: _physios
              .map((p) => AppDropdownOption<String>(value: p.id, label: p.name))
              .toList(),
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
                    _BookSlotPreviewHost(preselectedPatient: newPatient),
              ),
            );
          },
        ),
      ),
    );
    if (!context.mounted || summary == null) return;
    AppSnackbar.success(context, message: 'Booked: $summary');
  }

  /// Opens [BookSlotPage] with optional [preselectedPatient].
  static Future<void> openBookSlot(
    BuildContext context, {
    BookSlotPatientOption? preselectedPatient,
  }) async {
    final summary = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) =>
            _BookSlotPreviewHost(preselectedPatient: preselectedPatient),
      ),
    );
    if (!context.mounted || summary == null) return;
    AppSnackbar.success(context, message: 'Booked: $summary');
  }
}

class _BookSlotPreviewHost extends StatefulWidget {
  const _BookSlotPreviewHost({this.preselectedPatient});

  final BookSlotPatientOption? preselectedPatient;

  @override
  State<_BookSlotPreviewHost> createState() => _BookSlotPreviewHostState();
}

class _BookSlotPreviewHostState extends State<_BookSlotPreviewHost> {
  late final List<BookSlotPatientOption> _allPatients;
  late String _selectedPatientId;
  String _selectedPhysioId = 'dr_anish';
  String _selectedDayId = '2026-11-06';
  String _selectedSlotId = '1400';
  String _selectedVisitType = 'first_assessment';
  final _noteController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _allPatients = widget.preselectedPatient != null
        ? <BookSlotPatientOption>[
            widget.preselectedPatient!,
            ...QuickActionPreviewFlows._defaultPatients,
          ]
        : QuickActionPreviewFlows._defaultPatients;
    _selectedPatientId = _allPatients.first.id;
  }

  List<BookSlotPatientOption> get _filteredPatients {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) {
      return widget.preselectedPatient != null
          ? <BookSlotPatientOption>[widget.preselectedPatient!]
          : <BookSlotPatientOption>[_allPatients.first];
    }
    return _allPatients.where((p) {
      return p.name.toLowerCase().contains(q) ||
          p.subtitle.toLowerCase().contains(q);
    }).toList();
  }

  String get _summary {
    final day = QuickActionPreviewFlows._days.firstWhere(
      (d) => d.id == _selectedDayId,
    );
    final slot = QuickActionPreviewFlows._slots.firstWhere(
      (s) => s.id == _selectedSlotId,
    );
    final physio = QuickActionPreviewFlows._physios.firstWhere(
      (p) => p.id == _selectedPhysioId,
    );
    final visitLabel = _selectedVisitType == 'follow_up'
        ? QuickActionPreviewFlows._bookSlotStrings.followUpSessionLabel
        : QuickActionPreviewFlows._bookSlotStrings.firstAssessmentLabel;
    return '${day.bsDayLabel} कार्तिक (${day.adDateLabel}) · ${slot.label} · ${physio.name} · $visitLabel';
  }

  @override
  Widget build(BuildContext context) {
    return BookSlotPage(
      strings: QuickActionPreviewFlows._bookSlotStrings,
      patients: _filteredPatients,
      selectedPatientId: _selectedPatientId,
      onPatientSelected: (id) => setState(() => _selectedPatientId = id),
      physios: QuickActionPreviewFlows._physios,
      selectedPhysioId: _selectedPhysioId,
      onPhysioSelected: (id) => setState(() => _selectedPhysioId = id),
      bsMonthYear: 'कार्तिक २०८३',
      adMonthYear: 'Nov 2026',
      days: QuickActionPreviewFlows._days,
      selectedDayId: _selectedDayId,
      onDaySelected: (id) => setState(() => _selectedDayId = id),
      timeSlots: QuickActionPreviewFlows._slots,
      selectedSlotId: _selectedSlotId,
      onSlotSelected: (id) => setState(() => _selectedSlotId = id),
      selectedVisitType: _selectedVisitType,
      onVisitTypeSelected: (type) => setState(() => _selectedVisitType = type),
      noteController: _noteController,
      summaryText: _summary,
      onPatientSearchChanged: (value) => setState(() => _query = value),
      onPatientSearchClear: () => setState(() => _query = ''),
      onConfirmBooking: () => Navigator.of(context).pop(_summary),
    );
  }
}
