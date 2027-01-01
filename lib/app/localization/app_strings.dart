import 'package:flutter/material.dart';

import 'app_locale_controller.dart';

/// Lightweight, strongly-typed English (`en`) / Nepali (`ne`) UI string catalog.
///
/// Reads the active locale from [AppLocaleController.instance] (or an explicit
/// [Locale]) so switching `preferred_language` in Profile updates the UI live.
@immutable
class AppStrings {
  const AppStrings._(this.isNepali);

  final bool isNepali;

  static AppStrings of(BuildContext context) {
    final code = Localizations.maybeLocaleOf(context)?.languageCode ??
        AppLocaleController.instance.languageCode;
    return AppStrings._(code == 'ne');
  }

  static AppStrings forLocale(Locale locale) =>
      AppStrings._(locale.languageCode == 'ne');

  String _t(String en, String ne) => isNepali ? ne : en;

  // ---------------------------------------------------------------------------
  // Common
  // ---------------------------------------------------------------------------
  String get retry => _t('Retry', 'फेरि प्रयास गर्नुहोस्');
  String get cancel => _t('Cancel', 'रद्द गर्नुहोस्');
  String get save => _t('Save', 'सेभ गर्नुहोस्');
  String get saveChanges => _t('Save changes', 'परिवर्तन सेभ गर्नुहोस्');
  String get saving => _t('Saving...', 'सेभ हुँदैछ...');
  String get edit => _t('Edit', 'सम्पादन');
  String get remove => _t('Remove', 'हटाउनुहोस्');
  String get delete => _t('Delete', 'मेटाउनुहोस्');
  String get deleting => _t('Deleting...', 'मेटाउँदै...');
  String get open => _t('Open', 'खोल्नुहोस्');
  String get closed => _t('Closed', 'बन्द');
  String get close => _t('Close', 'बन्द गर्नुहोस्');
  String get details => _t('Details', 'विवरण');
  String get keep => _t('Keep', 'राख्नुहोस्');
  String get logOut => _t('Log out', 'लगआउट');
  String get logOutConfirm => _t(
    'Are you sure you want to log out of your account?',
    'के तपाईं आफ्नो खाताबाट लगआउट गर्न निश्चित हुनुहुन्छ?',
  );
  String get loadMore => _t('Load more', 'थप हेर्नुहोस्');
  String get loading => _t('Loading...', 'लोड हुँदैछ...');
  String get clearSearch => _t('Clear search', 'खोजी खाली गर्नुहोस्');
  String get clearFilters => _t('Clear filters', 'फिल्टर हटाउनुहोस्');
  String get resetFilters => _t('Reset filters', 'फिल्टर रिसेट गर्नुहोस्');
  String get copiedToClipboard =>
      _t('Copied to clipboard', 'क्लिपबोर्डमा कपी भयो');
  String get notProvided => _t('Not provided', 'उल्लेख छैन');
  String get all => _t('All', 'सबै');
  String get month => _t('Month', 'महिना');
  String get year => _t('Year', 'वर्ष');
  String get from => _t('From', 'देखि');
  String get to => _t('To', 'सम्म');
  String get selectDate => _t('Select date', 'मिति छान्नुहोस्');
  String get clearDate => _t('Clear date', 'मिति हटाउनुहोस्');
  String get category => _t('Category', 'श्रेणी');
  String get allCategories => _t('All categories', 'सबै श्रेणीहरू');
  String get period => _t('Period', 'अवधि');
  String get selectPeriod => _t('Select period', 'अवधि छान्नुहोस्');
  String get branch => _t('Branch', 'शाखा');
  String get allBranches => _t('All branches', 'सबै शाखाहरू');
  String get physiotherapist => _t('Physiotherapist', 'फिजियोथेरापिस्ट');
  String get allPhysios => _t('All physios', 'सबै फिजियो');
  String get allPhysiotherapists =>
      _t('All Physiotherapists', 'सबै फिजियोथेरापिस्ट');
  String get total => _t('Total', 'जम्मा');
  String get subtotal => _t('Subtotal', 'उप-जम्मा');
  String get discount => _t('Discount', 'छुट');
  String get vat => _t('VAT', 'भ्याट');
  String get paid => _t('Paid', 'भुक्तानी भयो');
  String get due => _t('Due', 'बाँकी');
  String get credit => _t('Credit', 'क्रेडिट');
  String get print => _t('Print', 'प्रिन्ट');
  String get pdf => _t('PDF', 'पीडीएफ');
  String get excel => _t('Excel', 'एक्सेल');
  String get excelCsv => _t('Excel (CSV)', 'एक्सेल (CSV)');
  String get cards => _t('Cards', 'कार्ड');
  String get table => _t('Table', 'तालिका');
  String get items => _t('Items', 'सामग्री/सेवा');
  String get payments => _t('Payments', 'भुक्तानीहरू');
  String get type => _t('Type', 'प्रकार');
  String get reason => _t('Reason', 'कारण');
  String get optional => _t('Optional', 'ऐच्छिक');
  String get optionalReason => _t('Optional reason', 'ऐच्छिक कारण');
  String get amount => _t('Amount', 'रकम');
  String get mode => _t('Mode', 'माध्यम');
  String get allModes => _t('All modes', 'सबै माध्यमहरू');
  String get patientId => _t('Patient ID', 'बिरामी आईडी');
  String get date => _t('Date', 'मिति');
  String get time => _t('Time', 'समय');
  String get physio => _t('Physio', 'फिजियो');
  String get invoice => _t('Invoice', 'बिल');
  String get course => _t('Course', 'कोर्स');
  String get packageLabel => _t('Package', 'प्याकेज');
  String get byPrefix => _t('by', 'द्वारा:');
  String get leftSuffix => _t('left', 'बाँकी');
  String qtyLabel(String qty) => isNepali ? 'परिमाण $qty' : 'Qty $qty';
  String rateLabel(String rate) => isNepali ? 'दर $rate' : 'Rate $rate';
  String discLabel(String disc) => isNepali ? 'छुट $disc' : 'Disc $disc';
  String dueWithAmount(String amount) =>
      isNepali ? 'बाँकी $amount' : 'Due $amount';
  String countBills(int count) => isNepali
      ? '$count बिल'
      : '$count ${count == 1 ? 'bill' : 'bills'}';
  String countItems(int count) => isNepali
      ? '$count वटा'
      : '$count item${count == 1 ? '' : 's'}';
  String countEvents(int count) => isNepali
      ? '$count घटना'
      : '$count event${count == 1 ? '' : 's'}';

  // ---------------------------------------------------------------------------
  // Bottom nav
  // ---------------------------------------------------------------------------
  String get navToday => _t('Today', 'आज');
  String get navPatients => _t('Patients', 'बिरामीहरू');
  String get navAppointments => _t('Appointments', 'अपोइन्टमेन्ट');
  String get navMore => _t('More', 'थप');
  String get quickActions => _t('Quick Actions', 'छिटो कार्यहरू');

  // ---------------------------------------------------------------------------
  // More menu
  // ---------------------------------------------------------------------------
  String get moreGroupMain => _t('Main', 'मुख्य');
  String get moreGroupClinical => _t('Clinical', 'क्लिनिकल');
  String get moreGroupFinancial => _t('Financial', 'आर्थिक');
  String get moreGroupOperations => _t('Operations', 'सञ्चालन');
  String get moreGroupClinic => _t('Clinic', 'क्लिनिक');

  String get menuDashboard => _t('Dashboard', 'ड्यासबोर्ड');
  String get menuConditions => _t('Conditions', 'अवस्थाहरू');
  String get menuBilling => _t('Billing', 'बिलिङ');
  String get menuDaybook => _t('Day Book', 'डे बुक');
  String get menuReferrals => _t('Referrals', 'रेफरल');
  String get menuStock => _t('Stock', 'स्टक');
  String get menuReports => _t('Reports', 'रिपोर्टहरू');
  String get menuCampaigns => _t('Campaigns', 'अभियानहरू');
  String get menuSettings => _t('Settings', 'सेटिङ्स');
  String get menuAuditLog => _t('Audit Log', 'अडिट लग');

  String groupLabel(String id, String fallback) => switch (id) {
    'main' => moreGroupMain,
    'clinical' => moreGroupClinical,
    'financial' => moreGroupFinancial,
    'operations' => moreGroupOperations,
    'clinic' => moreGroupClinic,
    _ => fallback,
  };

  String menuItemLabel(String id, String fallback) => switch (id) {
    'dashboard' => menuDashboard,
    'conditions' => menuConditions,
    'billing' => menuBilling,
    'daybook' => menuDaybook,
    'referrals' => menuReferrals,
    'stock' => menuStock,
    'reports' => menuReports,
    'campaigns' => menuCampaigns,
    'settings' => menuSettings,
    'audit_log' => menuAuditLog,
    _ => fallback,
  };

  // ---------------------------------------------------------------------------
  // Profile screen
  // ---------------------------------------------------------------------------
  String get profileTitle => _t('Profile', 'प्रोफाइल');
  String get accountDetails => _t('Account details', 'खाता विवरण');
  String get fullName => _t('Full name', 'पूरा नाम');
  String get fullNameHint =>
      _t('Enter your full name', 'आफ्नो पूरा नाम लेख्नुहोस्');
  String get email => _t('Email', 'इमेल');
  String get phone => _t('Phone', 'फोन');
  String get role => _t('Role', 'भूमिका');
  String get preferredLanguage => _t('Preferred language', 'मनपर्ने भाषा');
  String get profileUpdated => _t('Profile updated.', 'प्रोफाइल अपडेट भयो।');
  String get profileLoadError =>
      _t('Could not load profile', 'प्रोफाइल लोड गर्न सकिएन');
  String get clinic => _t('CLINIC', 'क्लिनिक');
  String get clinics => _t('CLINICS', 'क्लिनिकहरू');
  String get plan => _t('PLAN', 'प्लान');
  String get security => _t('SECURITY', 'सुरक्षा');
  String get password => _t('Password', 'पासवर्ड');
  String get twoFactorAuth => _t('Two-factor auth', 'टु-फ्याक्टर सुरक्षा');
  String get recoveryCodesLeft =>
      _t('Recovery codes left', 'बाँकी रिकभरी कोड');
  String get statusSet => _t('Set', 'सेट छ');
  String get statusNotSet => _t('Not set', 'सेट छैन');
  String get statusEnabled => _t('Enabled', 'सक्रिय');
  String get statusOff => _t('Off', 'बन्द');
  String daysLeft(int count) => isNepali
      ? '$count दिन बाँकी'
      : '$count day${count == 1 ? '' : 's'} left';
  String dueBs(String bs) => isNepali ? 'म्याद $bs बि.सं.' : 'Due $bs BS';

  // ---------------------------------------------------------------------------
  // Billing (overview, NewBillPage, BillDetailPage)
  // ---------------------------------------------------------------------------
  String get billingTitle => _t('Billing', 'बिलिङ');
  String get newBill => _t('New bill', 'नयाँ बिल');
  String get billDetailTitle => _t('Bill detail', 'बिल विवरण');
  String get tabToday => _t('Today', 'आज');
  String get tabDues => _t('Dues', 'बाँकी');
  String get tabDrafts => _t('Drafts', 'ड्राफ्ट');
  String get tabAll => _t('All', 'सबै');
  String get tabPackages => _t('Packages', 'प्याकेजहरू');
  String get kpiBilled => _t('BILLED', 'कुल बिल');
  String get kpiDue => _t('DUE', 'बाँकी');
  String get kpiPackages => _t('PACKAGES', 'प्याकेजहरू');
  String get kpiSessionsLeft => _t('SESSIONS LEFT', 'बाँकी सेसन');
  String get kpiPending => _t('Pending', 'बाँकी छ');
  String get kpiAllSettled => _t('All settled', 'सबै चुक्ता');
  String get kpiActiveNow => _t('Active now', 'सक्रिय');
  String get kpiRemaining => _t('Remaining', 'बाँकी');
  String get billingSearchHint => _t(
    'Bill no., patient name, ID or phone',
    'बिल नं., बिरामीको नाम, आईडी वा फोन',
  );
  String get packageSearchHint =>
      _t('Search patient or package', 'बिरामी वा प्याकेज खोज्नुहोस्');
  String get todaysBills => _t("Today's bills", 'आजका बिलहरू');
  String get unpaidPartPaidBills =>
      _t('Unpaid & part-paid bills', 'बाँकी र आंशिक भुक्तानी बिलहरू');
  String get draftBills => _t('Draft bills', 'ड्राफ्ट बिलहरू');
  String get allBills => _t('All bills', 'सबै बिलहरू');
  String get activePackages => _t('Active packages', 'सक्रिय प्याकेजहरू');
  String get noBillsToday => _t('No bills today', 'आज कुनै बिल छैन');
  String get noDueBills => _t('No due bills', 'कुनै बाँकी बिल छैन');
  String get noDraftBills => _t('No draft bills', 'कुनै ड्राफ्ट बिल छैन');
  String get noBillsYet => _t('No bills yet', 'अहिलेसम्म कुनै बिल छैन');
  String get noActivePackages =>
      _t('No active packages', 'कुनै सक्रिय प्याकेज छैन');
  String get noActivePackagesMessage => _t(
    'Patient treatment packages in use will appear here.',
    'प्रयोगमा रहेका बिरामी उपचार प्याकेजहरू यहाँ देखिनेछन्।',
  );
  String get noMatchingBillsMessage => _t(
    'Bills matching this tab will appear here once loaded.',
    'यस ट्याबसँग मिल्ने बिलहरू लोड भएपछि यहाँ देखिनेछन्।',
  );
  String get couldNotLoadBills =>
      _t('Could not load bills', 'बिलहरू लोड गर्न सकिएन');
  String get couldNotLoadBill =>
      _t('Could not load bill', 'बिल लोड गर्न सकिएन');
  String get couldNotLoadPackages =>
      _t('Could not load packages', 'प्याकेजहरू लोड गर्न सकिएन');
  String get noBillSelected =>
      _t('No bill selected', 'कुनै बिल छानिएको छैन');
  String get noBillSelectedMessage => _t(
    'Select a bill from the Billing list to view details.',
    'विवरण हेर्न बिलिङ सूचीबाट एउटा बिल छान्नुहोस्।',
  );
  String validTill(String date) =>
      isNepali ? '$date सम्म मान्य' : 'Valid till $date';
  String get priceCategory => _t('Price category', 'मूल्य श्रेणी');
  String get selectCategory => _t('Select category', 'श्रेणी छान्नुहोस्');
  String get addCatalogItemHint => _t(
    '+ Add service, package or product',
    '+ सेवा, प्याकेज वा सामग्री थप्नुहोस्',
  );
  String get addCatalogItemTitle => _t(
    'Add service, package or product',
    'सेवा, प्याकेज वा सामग्री थप्नुहोस्',
  );
  String get searchCatalogItemHint => _t(
    'Search service, package or product...',
    'सेवा, प्याकेज वा सामग्री खोज्नुहोस्...',
  );
  String get noMatchingItems =>
      _t('No matching items', 'मिल्ने सामग्री भेटिएन');
  String get addOtherItem => _t('+ Other item', '+ अन्य वस्तु');
  String get removeItem => _t('Remove item', 'वस्तु हटाउनुहोस्');
  String get extraDiscount => _t('Extra discount', 'थप छुट');
  String get buyerDetailsToggle => _t(
    'Buyer details (company / PAN)',
    'खरिदकर्ताको विवरण (कम्पनी / प्यान)',
  );
  String get companyBuyerName =>
      _t('Company / buyer name', 'कम्पनी / खरिदकर्ताको नाम');
  String get panNumber => _t('PAN number', 'प्यान नम्बर');
  String get paymentNow => _t('Payment now', 'अहिलेको भुक्तानी');
  String get splitPayment => _t('+ Split payment', '+ भुक्तानी बाँड्नुहोस्');
  String get removePayment => _t('Remove payment', 'भुक्तानी हटाउनुहोस्');
  String get issuing => _t('Issuing...', 'जारी हुँदैछ...');
  String get issueBill => _t('Issue bill', 'बिल जारी गर्नुहोस्');
  String get issueBillNote => _t(
    "After issuing, the bill can't be edited (only credited).",
    'जारी गरेपछि बिल सम्पादन गर्न मिल्दैन (क्रेडिट नोट मात्र जारी गर्न सकिन्छ)।',
  );
  String get discardDraft => _t('Discard draft', 'ड्राफ्ट हटाउनुहोस्');
  String get noItems => _t('No items.', 'कुनै वस्तु छैन।');
  String get noPaymentsRecorded =>
      _t('No payments recorded.', 'कुनै भुक्तानी दर्ता छैन।');
  String get sendSms => _t('Send SMS', 'SMS पठाउनुहोस्');
  String get creditNoteEllipsis => _t('Credit note...', 'क्रेडिट नोट...');

  // ---------------------------------------------------------------------------
  // Today
  // ---------------------------------------------------------------------------
  String get todayQueueTitle =>
      _t('Queue & Appointments', 'पालो र अपोइन्टमेन्ट');
  String get todaySearchHint => _t(
    'Search patient, ID, or condition...',
    'बिरामी, आईडी वा समस्या खोज्नुहोस्...',
  );
  String get kpiAppointmentsToday =>
      _t('Appointments Today', 'आजका अपोइन्टमेन्ट');
  String get kpiNewPatients => _t('New Patients', 'नयाँ बिरामी');
  String get kpiCollectedToday => _t('Collected Today', 'आज उठेको रकम');
  String get kpiPendingDues => _t('Pending Dues', 'बाँकी रकम');
  String get noAppointments => _t('No appointments', 'कुनै अपोइन्टमेन्ट छैन');
  String get noAppointmentsMessage => _t(
    'Appointments will appear here once loaded.',
    'अपोइन्टमेन्टहरू लोड भएपछि यहाँ देखिनेछन्।',
  );
  String get couldNotLoadQueue =>
      _t('Could not load queue', 'पालो लोड गर्न सकिएन');
  String get statusAll => _t('All', 'सबै');
  String get statusBooked => _t('Booked', 'बुक गरिएको');
  String get statusCheckedIn => _t('Checked In', 'आइपुगेका');
  String get statusInSession => _t('In Session', 'सेसनमा');
  String get statusCompleted => _t('Completed', 'सम्पन्न');
  String get statusCancelled => _t('Cancelled', 'रद्द');
  String get statusNoShow => _t('No-show', 'अनुपस्थित');
  String get actionCheckIn => _t('Check In', 'चेक इन');
  String get actionStartSession => _t('Start Session', 'सेसन सुरु');
  String get actionComplete => _t('Complete', 'सम्पन्न');
  String get cancelAppointment =>
      _t('Cancel appointment', 'अपोइन्टमेन्ट रद्द गर्नुहोस्');
  String get cancelVisit => _t('Cancel visit', 'भेट रद्द गर्नुहोस्');
  String get appointmentDetails =>
      _t('Appointment details', 'अपोइन्टमेन्ट विवरण');
  String get upcoming => _t('Upcoming', 'आगामी');
  String get appointmentRequests =>
      _t('Appointment Requests', 'अपोइन्टमेन्ट अनुरोधहरू');
  String todaysQueueCount(int n) =>
      isNepali ? 'आजको पालो ($n)' : "Today's Queue ($n)";
  String todaysClassesCount(int n) =>
      isNepali ? 'आजका कक्षाहरू ($n)' : "Today's Classes ($n)";
  String arrivedRatio(int arrived, int total) => isNepali
      ? '$arrived/$total आइपुगे'
      : '$arrived/$total arrived';
  String newInMonth(int count, String monthLabel) => isNepali
      ? (monthLabel.isNotEmpty
            ? '$monthLabel मा $count'
            : 'यस महिना $count')
      : (monthLabel.isNotEmpty
            ? '$count in $monthLabel'
            : '$count this month');
  String billedAmount(String amount) =>
      isNepali ? 'कुल बिल $amount' : 'Billed $amount';

  // ---------------------------------------------------------------------------
  // Patients
  // ---------------------------------------------------------------------------
  String get patientsTitle => _t('Patients', 'बिरामीहरू');
  String get patientsSearchHint => _t(
    'Search name, ID, or phone...',
    'नाम, आईडी वा फोन खोज्नुहोस्...',
  );
  String get noPatients => _t('No patients', 'कुनै बिरामी छैन');
  String get noPatientsMessage => _t(
    'Patients will appear here once loaded.',
    'बिरामीहरू लोड भएपछि यहाँ देखिनेछन्।',
  );
  String get couldNotLoadPatients =>
      _t('Could not load patients', 'बिरामीहरू लोड गर्न सकिएन');
  String get registered => _t('Registered', 'दर्ता भएको');
  String get patientDetailsTitle => _t('Patient details', 'बिरामी विवरण');
  String get tabOverview => _t('Overview', 'सारांश');
  String get tabSessions => _t('Sessions', 'सेसनहरू');
  String get tabAssessments => _t('Assessments', 'मूल्याङ्कन');
  String get tabBilling => _t('Billing', 'बिलिङ');
  String get callLabel => _t('Call', 'कल गर्नुहोस्');
  String get bookNextSession =>
      _t('Book Next Session', 'अर्को सेसन बुक गर्नुहोस्');

  // ---------------------------------------------------------------------------
  // Appointments
  // ---------------------------------------------------------------------------
  String get appointmentsTitle => _t('Appointments', 'अपोइन्टमेन्ट');
  String get selectPhysioTitle =>
      _t('Select Physiotherapist', 'फिजियोथेरापिस्ट छान्नुहोस्');
  String get searchPhysioHint =>
      _t('Search physiotherapist...', 'फिजियोथेरापिस्ट खोज्नुहोस्...');
  String get noMatchingPhysios =>
      _t('No matching physiotherapists', 'मिल्ने फिजियोथेरापिस्ट भेटिएन');
  String get noAppointmentsFound =>
      _t('No appointments found', 'कुनै अपोइन्टमेन्ट भेटिएन');
  String get noAppointmentsFoundMessage => _t(
    'Try switching the date, physiotherapist, or status filter.',
    'मिति, फिजियोथेरापिस्ट वा अवस्था फिल्टर परिवर्तन गरी हेर्नुहोस्।',
  );
  String get couldNotLoadAppointments =>
      _t('Could not load appointments', 'अपोइन्टमेन्ट लोड गर्न सकिएन');
  String get appointmentType => _t('Appointment type', 'अपोइन्टमेन्ट प्रकार');
  String get selectAtLeastOneDay =>
      _t('Select at least one day.', 'कम्तीमा एक दिन छान्नुहोस्।');
  String get bookSlotTitle => _t('Book slot', 'समय बुक गर्नुहोस्');
  String get confirmBooking => _t('Confirm booking', 'बुकिङ पुष्टि गर्नुहोस्');

  // ---------------------------------------------------------------------------
  // Day Book
  // ---------------------------------------------------------------------------
  String get dayBookTitle => _t('Day Book', 'डे बुक');
  String get tabRegister => _t('Register', 'रजिस्टर');
  String get tabExpenses => _t('Expenses', 'खर्च');
  String get tabMonth => _t('Month', 'महिना');
  String get couldNotLoadDayBook =>
      _t('Could not load Day Book', 'डे बुक लोड गर्न सकिएन');
  String get moreDetails => _t('More details', 'थप विवरण');
  String get noEntriesOnDay =>
      _t('No entries on this day.', 'यस दिन कुनै दर्ता छैन।');
  String get noEntriesOnDayMessage => _t(
    'Recorded sessions and payments will appear here.',
    'दर्ता भएका सेसन र भुक्तानीहरू यहाँ देखिनेछन्।',
  );
  String get collectedByMode =>
      _t('Collected by mode', 'माध्यम अनुसार उठेको रकम');
  String get expensesToday => _t('Expenses today', 'आजको खर्च');
  String get previousDay => _t('Previous day', 'अघिल्लो दिन');
  String get nextDay => _t('Next day', 'अर्को दिन');
  String get patientsLabel => _t('Patients', 'बिरामीहरू');
  String get collected => _t('Collected', 'उठेको रकम');
  String get wholeDay => _t('Whole day', 'पूरा दिन');
  String get expectedCash => _t('Expected Cash', 'अपेक्षित नगद');
  String get drawerOpen => _t('Drawer open', 'गल्ला खुला');
  String get drawerClosed => _t('Drawer closed', 'गल्ला बन्द');
  String get duesCreated => _t('Dues Created', 'सिर्जना भएको बाँकी');
  String get unpaidToday => _t('Unpaid today', 'आज बाँकी');
  String get expectedCashInDrawer =>
      _t('Expected cash in drawer', 'गल्लामा अपेक्षित नगद');
  String get closeDay => _t('Close day', 'दिन बन्द गर्नुहोस्');
  String get reopenDay => _t('Reopen day', 'दिन फेरि खोल्नुहोस्');
  String get patientCameForSession =>
      _t('Patient came for session', 'बिरामी सेसनका लागि आए');
  String get accountantExport =>
      _t('Accountant export', 'लेखापाल निर्यात');
  String get addExpense => _t('Add expense', 'खर्च थप्नुहोस्');
  String get categories => _t('Categories', 'श्रेणीहरू');
  String get noExpensesFound =>
      _t('No expenses found.', 'कुनै खर्च भेटिएन।');
  String get noExpensesFoundMessage => _t(
    'Recorded clinic expenses will appear here.',
    'दर्ता भएका क्लिनिक खर्चहरू यहाँ देखिनेछन्।',
  );
  String get paidToPrefix => _t('Paid to:', 'भुक्तानी प्राप्तकर्ता:');
  String get patientsVisits => _t('Patients (visits)', 'बिरामी (भेट संख्या)');
  String get expenses => _t('Expenses', 'खर्चहरू');
  String get net => _t('Net', 'खुद');
  String get collectedMinusExpenses =>
      _t('Collected − expenses', 'उठेको रकम − खर्च');
  String get noMonthlySummaryYet =>
      _t('No monthly summary yet', 'मासिक सारांश उपलब्ध छैन');
  String get noMonthlySummaryMessage => _t(
    'Monthly Day Book totals will appear here once loaded.',
    'मासिक डे बुक जम्मा लोड भएपछि यहाँ देखिनेछ।',
  );
  String get dailyBreakdown => _t('Daily breakdown', 'दैनिक विवरण');
  String get noDailyRecordsLoaded =>
      _t('No daily records loaded.', 'कुनै दैनिक रेकर्ड लोड छैन।');
  String get billedLabel => _t('Billed', 'बिल गरिएको');
  String get expensesByCategory =>
      _t('Expenses by category', 'श्रेणी अनुसार खर्च');
  String get noExpensesByCategoryLoaded =>
      _t('No expenses by category loaded.', 'श्रेणी अनुसार खर्च उपलब्ध छैन।');

  // ---------------------------------------------------------------------------
  // Stock
  // ---------------------------------------------------------------------------
  String get stockTitle => _t('Stock', 'स्टक');
  String get stockSubtitle => _t(
    "Braces, supports, tape and other items. Enter purchases when goods arrive; sell them on a patient's bill.",
    'ब्रेस, सपोर्ट, टेप र अन्य सामग्रीहरू। सामान आएपछि खरिद दर्ता गर्नुहोस्; बिरामीको बिलबाट बिक्री गर्नुहोस्।',
  );
  String get tabStock => _t('Stock', 'स्टक');
  String get tabPurchases => _t('Purchases', 'खरिदहरू');
  String get tabSuppliers => _t('Suppliers', 'आपूर्तिकर्ताहरू');
  String get couldNotLoadStock =>
      _t('Could not load stock', 'स्टक लोड गर्न सकिएन');
  String get stockValue => _t('Stock Value', 'स्टक मूल्य');
  String get lowStock => _t('Low Stock', 'कम स्टक');
  String get needsReorder => _t('Needs reorder', 'पुनः अर्डर आवश्यक');
  String get allStocked => _t('All stocked', 'पर्याप्त स्टक छ');
  String get lowStockOnly => _t('Low stock only', 'कम स्टक मात्र');
  String get stockItemSearchHint =>
      _t('Item name or SKU / barcode', 'वस्तुको नाम वा SKU / बारकोड');
  String get addItem => _t('Add item', 'वस्तु थप्नुहोस्');
  String get inventoryItems => _t('Inventory Items', 'स्टक वस्तुहरू');
  String get noStockItemsYet =>
      _t('No stock items yet', 'अहिलेसम्म कुनै स्टक वस्तु छैन');
  String get noStockItemsMessage => _t(
    'Add braces, supports, tape and other items to track quantities and value.',
    'परिमाण र मूल्य ट्र्याक गर्न ब्रेस, सपोर्ट, टेप र अन्य वस्तु थप्नुहोस्।',
  );
  String get lowLabel => _t('Low', 'कम');
  String get reorderAt => _t('Reorder at', 'पुनः अर्डर तह');
  String get salePrice => _t('Sale price', 'बिक्री मूल्य');
  String get valueCost => _t('Value (cost)', 'मूल्य (लागत)');
  String get stockValueAtAvgCost =>
      _t('Stock value at average cost', 'औसत लागतमा स्टक मूल्य');
  String get totalPurchases => _t('Total Purchases', 'कुल खरिद');
  String get totalDue => _t('Total Due', 'कुल बाँकी');
  String get unpaidBalance => _t('Unpaid balance', 'तिर्न बाँकी रकम');
  String get allPaid => _t('All paid', 'सबै भुक्तानी भयो');
  String get purchaseSearchHint => _t(
    "PUR no., supplier's bill no. or supplier",
    'PUR नं., आपूर्तिकर्ता बिल नं. वा आपूर्तिकर्ता',
  );
  String get newPurchase => _t('New purchase', 'नयाँ खरिद');
  String get notFullyPaid => _t('Not fully paid', 'पूर्ण भुक्तानी नभएको');
  String get supplierBills => _t('Supplier Bills', 'आपूर्तिकर्ता बिलहरू');
  String get noPurchasesYet =>
      _t('No purchases yet', 'अहिलेसम्म कुनै खरिद छैन');
  String get noPurchasesMessage => _t(
    'Enter supplier bills when goods arrive to increase stock levels.',
    'स्टक बढाउन सामान आएपछि आपूर्तिकर्ताको बिल दर्ता गर्नुहोस्।',
  );
  String get suppliers => _t('Suppliers', 'आपूर्तिकर्ताहरू');
  String get activeVendors => _t('Active vendors', 'सक्रिय विक्रेता');
  String get netCredit => _t('Net Credit', 'खुद क्रेडिट');
  String get netDue => _t('Net Due', 'खुद बाँकी');
  String get payable => _t('Payable', 'तिर्नुपर्ने');
  String get supplierCredit => _t('Supplier credit', 'आपूर्तिकर्ता क्रेडिट');
  String get supplierSearchHint =>
      _t('Name, phone or PAN', 'नाम, फोन वा प्यान');
  String get addSupplier => _t('Add supplier', 'आपूर्तिकर्ता थप्नुहोस्');
  String get suppliersDirectory =>
      _t('Suppliers Directory', 'आपूर्तिकर्ता सूची');
  String get noSuppliersYet =>
      _t('No suppliers yet', 'अहिलेसम्म कुनै आपूर्तिकर्ता छैन');
  String get noSuppliersMessage => _t(
    'Add vendors you buy stock items from to track bills and dues.',
    'बिल र बाँकी ट्र्याक गर्न सामान खरिद गर्ने विक्रेता थप्नुहोस्।',
  );
  String get nothingDue => _t('Nothing due', 'कुनै बाँकी छैन');
  String itemsShown(int count) => isNepali
      ? '$count वस्तु देखाइएको'
      : '$count item${count == 1 ? '' : 's'} shown';

  // ---------------------------------------------------------------------------
  // Referrals
  // ---------------------------------------------------------------------------
  String get referralsTitle => _t('Referrals', 'रेफरल');
  String get referralsSubtitle => _t(
    'Patients referred by doctors. Doctors send them online from the doctor portal or with a printed slip.',
    'डाक्टरहरूले पठाएका बिरामीहरू। डाक्टरहरूले पोर्टल वा प्रिन्ट गरिएको स्लिपबाट रेफर गर्दछन्।',
  );
  String get tabReferrals => _t('Referrals', 'रेफरल');
  String get tabDoctors => _t('Doctors', 'डाक्टरहरू');
  String get tabTopReferrers => _t('Top referrers', 'शीर्ष रेफरर');
  String get tabSharing => _t('Sharing', 'साझेदारी');
  String get couldNotLoadReferrals =>
      _t('Could not load referrals', 'रेफरल लोड गर्न सकिएन');
  String get referralFilterNew => _t('New', 'नयाँ');
  String get referralFilterBooked => _t('Booked', 'बुक गरिएको');
  String get referralFilterInTreatment => _t('In treatment', 'उपचारमा');
  String get referralFilterUnread => _t('Unread messages', 'नपढिएका सन्देश');
  String get referralSearchHint =>
      _t('Code, patient, phone or doctor', 'कोड, बिरामी, फोन वा डाक्टर');
  String get addReferral => _t('Add referral', 'रेफरल थप्नुहोस्');
  String get noReferralsHere => _t('No referrals here', 'यहाँ कुनै रेफरल छैन');
  String get noReferralsMessage => _t(
    'Referrals from doctors, and ones you record at the desk, are listed here.',
    'डाक्टरबाट आएका र डेस्कबाट दर्ता गरिएका रेफरलहरू यहाँ देखिनेछन्।',
  );
  String get doctorSearchHint =>
      _t('Name, NMC no., phone or hospital', 'नाम, NMC नं., फोन वा अस्पताल');
  String get festivalGreeting => _t('Festival greeting', 'चाडपर्व शुभकामना');
  String get addDoctor => _t('Add doctor', 'डाक्टर थप्नुहोस्');
  String get createDoctorPortal =>
      _t('Create doctor portal', 'डाक्टर पोर्टल बनाउनुहोस्');
  String get noDoctorsYet => _t('No doctors yet', 'अहिलेसम्म कुनै डाक्टर छैन');
  String get noDoctorsMessage => _t(
    'Add the doctors who refer patients to you, then invite them to the doctor portal.',
    'बिरामी रेफर गर्ने डाक्टरहरू थप्नुहोस् र डाक्टर पोर्टलमा निमन्त्रणा पठाउनुहोस्।',
  );
  String get visitedLabel => _t('Visited', 'आएका');
  String get revenueLabel => _t('Revenue', 'आम्दानी');
  String get noReferralsForPeriod =>
      _t('No referrals for this period.', 'यस अवधिमा कुनै रेफरल छैन।');
  String get cameLabel => _t('Came', 'आए');
  String get waitingLabel => _t('Waiting', 'प्रतीक्षामा');
  String get dischargedLabel => _t('Discharged', 'डिस्चार्ज');
  String get droppedLabel => _t('Dropped', 'छोडेका');
  String get whatDoctorsSee =>
      _t('What referring doctors see', 'रेफर गर्ने डाक्टरले देख्ने विवरण');
  String get smsToDoctors => _t('SMS to doctors', 'डाक्टरलाई SMS');
  String get sendSmsToDoctors =>
      _t('Send SMS to doctors', 'डाक्टरलाई SMS पठाउनुहोस्');
  String get smsLanguage => _t('SMS language', 'SMS भाषा');
  String get selectLanguage => _t('Select language', 'भाषा छान्नुहोस्');
  String get smsWording => _t('SMS wording', 'SMS शब्दावली');
  String get noSmsTemplatesLoaded =>
      _t('No SMS templates loaded', 'कुनै SMS टेम्प्लेट लोड छैन');
  String get sendThisMessage =>
      _t('Send this message', 'यो सन्देश पठाउनुहोस्');

  // ---------------------------------------------------------------------------
  // Reports
  // ---------------------------------------------------------------------------
  String get reportsTitle => _t('Reports', 'रिपोर्टहरू');
  String get reportsSubtitle => _t(
    'Choose a report to review period totals and export to Excel or PDF.',
    'अवधिको कुल विवरण हेर्न र एक्सेल वा पीडीएफमा निर्यात गर्न रिपोर्ट छान्नुहोस्।',
  );
  String get searchReports => _t('Search reports', 'रिपोर्ट खोज्नुहोस्');
  String get couldNotLoadReports =>
      _t('Could not load reports', 'रिपोर्टहरू लोड गर्न सकिएन');
  String get couldNotLoadReport =>
      _t('Could not load report', 'रिपोर्ट लोड गर्न सकिएन');
  String get noMatchingReports =>
      _t('No matching reports', 'मिल्ने रिपोर्ट भेटिएन');
  String get tryDifferentKeyword =>
      _t('Try a different keyword.', 'अर्को शब्द खोजेर हेर्नुहोस्।');
  String get noReportsLoadedYet =>
      _t('No reports loaded yet', 'अहिलेसम्म कुनै रिपोर्ट लोड छैन');
  String get noReportsLoadedMessage => _t(
    'Available reports will appear here once connected to the API.',
    'API जडान भएपछि उपलब्ध रिपोर्टहरू यहाँ देखिनेछन्।',
  );
  String get noReportDataYet =>
      _t('No report data yet', 'रिपोर्ट डेटा उपलब्ध छैन');
  String get noReportDataMessage => _t(
    'Rows for the selected period will appear here once loaded.',
    'छानिएको अवधिको विवरण लोड भएपछि यहाँ देखिनेछ।',
  );
  String get reportExportFootnote => _t(
    'Exports are recorded in the audit log.',
    'निर्यातहरू अडिट लगमा दर्ता हुन्छन्।',
  );

  // ---------------------------------------------------------------------------
  // Campaigns
  // ---------------------------------------------------------------------------
  String get campaignsTitle => _t('Campaigns', 'अभियानहरू');
  String get campaignsSubtitle => _t(
    'Festival greetings, health tips and news by email, only to patients who agreed to receive them. Each email has an unsubscribe link.',
    'चाडपर्व शुभकामना, स्वास्थ्य सुझाव र समाचार इमेलमार्फत (सहमति दिएका बिरामीलाई मात्र)। प्रत्येक इमेलमा अनसब्स्क्राइब लिंक हुन्छ।',
  );
  String get newCampaign => _t('New campaign', 'नयाँ अभियान');
  String get couldNotLoadCampaigns =>
      _t('Could not load campaigns', 'अभियानहरू लोड गर्न सकिएन');
  String get noCampaignsYet =>
      _t('No campaigns yet', 'अहिलेसम्म कुनै अभियान छैन');
  String get noCampaignsMessage => _t(
    'Create an email campaign for festival greetings, health tips, or clinic updates.',
    'चाडपर्व शुभकामना, स्वास्थ्य सुझाव वा क्लिनिक अपडेटका लागि इमेल अभियान बनाउनुहोस्।',
  );
  String get emailCampaigns => _t('EMAIL CAMPAIGNS', 'इमेल अभियानहरू');
  String get startFrom => _t('Start from', 'टेम्प्लेटबाट सुरु');
  String get campaignNameForYou =>
      _t('Name (for you)', 'नाम (तपाईंका लागि)');
  String get emailSubject => _t('Email subject', 'इमेल विषय');
  String get messageLabel => _t('Message', 'सन्देश');
  String get sendTo => _t('Send to', 'कसमा पठाउने');
  String get selectAudience =>
      _t('Select audience', 'प्राप्तकर्ता छान्नुहोस्');
  String get saveAndPreview =>
      _t('Save and preview', 'सेभ गरी पूर्वावलोकन गर्नुहोस्');
  String get campaignPreview => _t('Campaign preview', 'अभियान पूर्वावलोकन');
  String get couldNotLoadPreview =>
      _t('Could not load preview', 'पूर्वावलोकन लोड गर्न सकिएन');
  String get messagePreview => _t('MESSAGE PREVIEW', 'सन्देश पूर्वावलोकन');
  String get deleteDraft => _t('Delete draft', 'ड्राफ्ट मेटाउनुहोस्');

  // ---------------------------------------------------------------------------
  // Audit Log
  // ---------------------------------------------------------------------------
  String get auditLogTitle => _t('Audit log', 'अडिट लग');
  String get auditLogSubtitleFallback =>
      _t('Activity history, newest first.', 'गतिविधि इतिहास, नयाँ पहिले।');
  String auditLogCountSubtitle(int count) => isNepali
      ? '$count घटना, नयाँ पहिले'
      : '$count event${count == 1 ? '' : 's'}, newest first';
  String get auditSearchHint =>
      _t('Search record or reason', 'रेकर्ड वा कारण खोज्नुहोस्');
  String get allActions => _t('All actions', 'सबै कार्यहरू');
  String get allAreas => _t('All areas', 'सबै क्षेत्रहरू');
  String get everyone => _t('Everyone', 'सबैजना');
  String get clearFromDate =>
      _t('Clear from date', 'सुरु मिति हटाउनुहोस्');
  String get clearToDate => _t('Clear to date', 'अन्त्य मिति हटाउनुहोस्');
  String get activityEvents => _t('ACTIVITY EVENTS', 'गतिविधि घटनाहरू');
  String get couldNotLoadAuditLog =>
      _t('Could not load audit log', 'अडिट लग लोड गर्न सकिएन');
  String get noMatchingEvents =>
      _t('No matching events', 'मिल्ने घटना भेटिएन');
  String get noMatchingEventsMessage => _t(
    'Try adjusting or clearing your filters.',
    'फिल्टर परिवर्तन वा खाली गरेर हेर्नुहोस्।',
  );
  String get noAuditEventsYet =>
      _t('No audit events yet', 'अहिलेसम्म कुनै अडिट घटना छैन');
  String get noAuditEventsMessage => _t(
    'Clinic activity and record changes will appear here once loaded.',
    'क्लिनिकका गतिविधि र परिवर्तनहरू लोड भएपछि यहाँ देखिनेछन्।',
  );

  // ---------------------------------------------------------------------------
  // Auth (Login, Forgot Password, OTP Verify, Auth Code)
  // ---------------------------------------------------------------------------
  String get signIn => _t('Sign in', 'साइन इन');
  String get signInSubheading => _t(
    'Sign in with your email and password',
    'आफ्नो इमेल र पासवर्डले साइन इन गर्नुहोस्',
  );
  String get emailHint => _t('name@email.com', 'name@email.com');
  String get emailRequiredError => _t(
    'Please enter your email address.',
    'कृपया आफ्नो इमेल ठेगाना लेख्नुहोस्।',
  );
  String get emailInvalidError => _t(
    'Please enter a valid email address.',
    'कृपया मान्य इमेल ठेगाना लेख्नुहोस्।',
  );
  String get passwordHint =>
      _t('Enter your password', 'आफ्नो पासवर्ड लेख्नुहोस्');
  String get passwordRequiredError =>
      _t('Please enter your password.', 'कृपया आफ्नो पासवर्ड लेख्नुहोस्।');
  String get showPassword => _t('Show password', 'पासवर्ड देखाउनुहोस्');
  String get hidePassword => _t('Hide password', 'पासवर्ड लुकाउनुहोस्');
  String get forgotPasswordQuestion =>
      _t('Forgot password?', 'पासवर्ड बिर्सनुभयो?');
  String get forgotPasswordTitle =>
      _t('Forgot password', 'पासवर्ड बिर्सनुभयो');
  String get forgotPasswordSubheading => _t(
    'Enter your email and we will send you a verification code.',
    'आफ्नो इमेल लेख्नुहोस्, हामी प्रमाणिकरण कोड पठाउनेछौं।',
  );
  String get sendCode => _t('Send code', 'कोड पठाउनुहोस्');
  String get backToSignIn =>
      _t('Back to sign in', 'साइन इनमा फर्कनुहोस्');
  String get verifyCodeTitle => _t('Verify code', 'कोड प्रमाणित गर्नुहोस्');
  String get verifyCodeSubheading => _t(
    'Enter the 6-digit code sent to',
    'पठाइएको ६ अंकको कोड लेख्नुहोस्',
  );
  String get verificationCode =>
      _t('Verification code', 'प्रमाणिकरण कोड');
  String get codeRequiredError => _t(
    'Please enter all 6 digits of the code.',
    'कृपया ६ वटै अंकको कोड लेख्नुहोस्।',
  );
  String get verify => _t('Verify', 'प्रमाणित गर्नुहोस्');
  String get resendCode => _t('Resend code', 'कोड पुनः पठाउनुहोस्');
  String get authCodeTitle =>
      _t('Authentication code', 'प्रमाणीकरण कोड');
  String get authCodeSubheading => _t(
    'Enter the 6-digit code from your authenticator app.',
    'आफ्नो अथेन्टिकेटर एपको ६ अंकको कोड लेख्नुहोस्।',
  );

  // ---------------------------------------------------------------------------
  // Dashboard
  // ---------------------------------------------------------------------------
  String get dashboardTitle => _t('Dashboard', 'ड्यासबोर्ड');
  String get viewWebsite => _t('View website', 'वेबसाइट हेर्नुहोस्');
  String get bookLabel => _t('Book', 'बुक');
  String get newPatientTitle => _t('New patient', 'नयाँ बिरामी');
  String get kpiNewPatientsToday =>
      _t('New patients today', 'आजका नयाँ बिरामी');
  String get kpiDuesToCollect =>
      _t('Dues to collect', 'उठाउन बाँकी रकम');
  String get comingUpToday => _t('Coming up today', 'आज आगामी');
  String get openToday => _t('Open Today', 'आज खोल्नुहोस्');
  String get noMoreAppointmentsToday =>
      _t('No more appointments today', 'आज थप अपोइन्टमेन्ट छैनन्');
  String get newBookingsTodayMessage => _t(
    'New bookings for today will show up here.',
    'आजका नयाँ बुकिङहरू यहाँ देखिनेछन्।',
  );
  String get finishSettingUp =>
      _t('Finish setting up', 'सेटअप पूरा गर्नुहोस्');
  String get continueSetup => _t('Continue setup', 'सेटअप जारी राख्नुहोस्');
  String get visitsLabel => _t('Visits', 'भेटहरू');
  String get topConditions => _t('Top conditions', 'प्रमुख समस्याहरू');
  String get noNewCasesYet =>
      _t('No new cases yet', 'अहिलेसम्म नयाँ केस छैन');
  String get topReferringDoctors =>
      _t('Top referring doctors', 'शीर्ष रेफर गर्ने डाक्टरहरू');
  String get noReferralsYet =>
      _t('No referrals yet', 'अहिलेसम्म कुनै रेफरल छैन');
  String get visitsPerPhysio =>
      _t('Visits per physio', 'फिजियो अनुसार भेट');
  String get noVisitsYet => _t('No visits yet', 'अहिलेसम्म कुनै भेट छैन');
  String get myWork => _t('My work', 'मेरो काम');
  String get billingToday => _t('Billing today', 'आजको बिलिङ');
  String get couldNotLoadDashboard =>
      _t('Could not load dashboard', 'ड्यासबोर्ड लोड गर्न सकिएन');
  String get visitsTodayLabel => _t('Visits today', 'आजका भेटहरू');
  String get patientsInTreatment =>
      _t('Patients in treatment', 'उपचारमा रहेका बिरामी');
  String get sessionsThisMonth =>
      _t('Sessions this month', 'यस महिनाका सेसन');
  String get assessmentsInDraft =>
      _t('Assessments in draft', 'ड्राफ्ट मूल्याङ्कन');
  String get leftUnpaidToday =>
      _t("Left unpaid on today's bills", 'आजका बिलमा तिर्न बाँकी');
  String get nothingYet => _t('Nothing yet', 'अहिलेसम्म छैन');
  String doneAndHereNow(int done, int here) => isNepali
      ? '$done सम्पन्न · $here अहिले यहाँ'
      : '$done done · $here here now';
  String visitsDoneRatio(int done, int total) => isNepali
      ? '$total मध्ये $done सम्पन्न'
      : '$done of $total done';
  String monthSoFar(String label) =>
      isNepali ? '$label (अहिलेसम्म)' : '$label so far';
  String comparedWithPrev(String prev) => isNepali
      ? '$prev को सोही दिनसँग तुलना'
      : 'Compared with $prev up to the same day';

  // ---------------------------------------------------------------------------
  // Conditions & Exercises
  // ---------------------------------------------------------------------------
  String get conditionsLibraryTitle =>
      _t('Conditions library', 'अवस्था पुस्तकालय');
  String get exerciseLibraryTitle =>
      _t('Exercise library', 'व्यायाम पुस्तकालय');
  String get tabConditions => _t('Conditions', 'अवस्थाहरू');
  String get tabExercises => _t('Exercises', 'व्यायामहरू');
  String get allRegions => _t('All regions', 'सबै क्षेत्र');
  String get bodyRegion => _t('Body region', 'शरीरको भाग');
  String get purposeLabel => _t('Purpose', 'उद्देश्य');
  String get prescriptionLabel => _t('Prescription', 'निर्देशन');
  String get templatesLabel => _t('Templates', 'टेम्प्लेट');
  String get activeLabel => _t('Active', 'सक्रिय');
  String get inactiveLabel => _t('Inactive', 'निष्क्रिय');
  String get websiteLibrary => _t('Website library', 'वेबसाइट पुस्तकालय');
  String get shownLabel => _t('Shown', 'देखाइएको');
  String get hiddenLabel => _t('Hidden', 'लुकाइएको');
  String get videoLink => _t('Video link', 'भिडियो लिंक');
  String get editExercise => _t('Edit exercise', 'व्यायाम सम्पादन');
  String get deleteExercise => _t('Delete exercise', 'व्यायाम मेटाउनुहोस्');
  String get newCondition => _t('New condition', 'नयाँ अवस्था');
  String get newExercise => _t('New exercise', 'नयाँ व्यायाम');
  String get deleteCondition => _t('Delete condition', 'अवस्था मेटाउनुहोस्');
  String get saveCondition => _t('Save condition', 'अवस्था सेभ गर्नुहोस्');
  String get couldNotLoadCondition =>
      _t('Could not load condition', 'अवस्था लोड गर्न सकिएन');
  String get couldNotLoadConditions =>
      _t('Could not load conditions', 'अवस्थाहरू लोड गर्न सकिएन');
  String get couldNotLoadExercises =>
      _t('Could not load exercises', 'व्यायामहरू लोड गर्न सकिएन');
  String get noConditionsYet =>
      _t('No conditions yet', 'अहिलेसम्म कुनै अवस्था छैन');
  String get noMatchingConditions =>
      _t('No matching conditions', 'मिल्ने अवस्था भेटिएन');
  String get noExercisesYet =>
      _t('No exercises yet', 'अहिलेसम्म कुनै व्यायाम छैन');
  String get noMatchingExercises =>
      _t('No matching exercises', 'मिल्ने व्यायाम भेटिएन');
  String get standardClinicalContent =>
      _t('Standard clinical content', 'मानक क्लिनिकल सामग्री');
  String get standardClinicalContentMsg => _t(
    "The library starts with standard content. Have your lead physiotherapist review and adjust it to your clinic's protocols before relying on it.",
    'पुस्तकालय मानक सामग्रीबाट सुरु हुन्छ। प्रयोग गर्नुअघि प्रमुख फिजियोथेरापिस्टबाट जाँच गरी क्लिनिक अनुसार परिमार्जन गर्नुहोस्।',
  );
  String get conditionSearchHint =>
      _t('Name, Nepali name or ICD-10', 'नाम, नेपाली नाम वा ICD-10');
  String get exerciseSearchHint =>
      _t('Name or purpose', 'नाम वा उद्देश्य');
  String get conditionDetails => _t('Condition details', 'अवस्था विवरण');
  String get exerciseDetails => _t('Exercise details', 'व्यायाम विवरण');
  String get nameLabel => _t('Name', 'नाम');
  String get nameNepaliLabel => _t('Name (Nepali)', 'नाम (नेपाली)');
  String get enterConditionName =>
      _t('Enter condition name', 'अवस्थाको नाम लेख्नुहोस्');
  String get enterExerciseName =>
      _t('Enter exercise name', 'व्यायामको नाम लेख्नुहोस्');
  String get optionalNepaliName =>
      _t('Optional Nepali name', 'ऐच्छिक नेपाली नाम');
  String get summaryLabel => _t('Summary', 'सारांश');
  String get redFlagsLabel => _t('Red flags', 'खतराका संकेत');
  String get difficultyLabel => _t('Difficulty', 'कठिनाइ स्तर');
  String get setsLabel => _t('Sets', 'सेट');
  String get repsLabel => _t('Reps', 'पटक');
  String get holdSecondsLabel => _t('Hold (s)', 'रोक्ने समय (से.)');
  String get instructionsLabel => _t('Instructions', 'निर्देशनहरू');
  String countConditions(int count) => isNepali
      ? '$count अवस्था'
      : (count == 1 ? '1 condition' : '$count conditions');
  String countExercises(int count) => isNepali
      ? '$count व्यायाम'
      : (count == 1 ? '1 exercise' : '$count exercises');

  // ---------------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------------
  String get settingsTitle => _t('Settings', 'सेटिङ्स');
  String get teamGroup => _t('Team', 'टोली');
  String get clinicDetails => _t('Clinic details', 'क्लिनिक विवरण');
  String get clinicDetailsSubtitle =>
      _t('Name, contact, address & PAN', 'नाम, सम्पर्क, ठेगाना र प्यान');
  String get branchHours => _t('Branch & hours', 'शाखा र समय');
  String get branchHoursSubtitle =>
      _t('Locations & opening schedules', 'स्थान र खुल्ने समय तालिका');
  String get staffTitle => _t('Staff', 'कर्मचारी');
  String get staffSubtitle =>
      _t('Team accounts & roles', 'टोलीका खाता र भूमिकाहरू');
  String get changePassword =>
      _t('Change password', 'पासवर्ड परिवर्तन गर्नुहोस्');
  String get changePasswordSubtitle =>
      _t('Update your account password', 'आफ्नो खाताको पासवर्ड अपडेट गर्नुहोस्');

  // ---------------------------------------------------------------------------
  // Enquiries, Recall list, Waitlist, Classes
  // ---------------------------------------------------------------------------
  String get enquiriesTitle => _t('Enquiries', 'सोधपुछ');
  String get couldNotLoadEnquiries =>
      _t('Could not load enquiries', 'सोधपुछ लोड गर्न सकिएन');
  String get statusContacted => _t('Contacted', 'सम्पर्क गरिएको');
  String get statusClosed => _t('Closed', 'बन्द');
  String get enquiryDetails => _t('Enquiry details', 'सोधपुछ विवरण');
  String get noNewEnquiries => _t('No new enquiries', 'नयाँ सोधपुछ छैन');
  String get noContactedEnquiries =>
      _t('No contacted enquiries', 'सम्पर्क गरिएको सोधपुछ छैन');
  String get noClosedEnquiries =>
      _t('No closed enquiries', 'बन्द सोधपुछ छैन');
  String get noEnquiriesYet =>
      _t('No enquiries yet', 'अहिलेसम्म कुनै सोधपुछ छैन');
  String get updateStatusUpper =>
      _t('UPDATE STATUS', 'अवस्था अपडेट गर्नुहोस्');
  String get preferredDate => _t('Preferred date', 'इच्छित मिति');
  String get sourcePage => _t('Source page', 'स्रोत पृष्ठ');
  String get receivedLabel => _t('Received', 'प्राप्त मिति');

  String get recallListTitle => _t('Recall list', 'पुनः सम्पर्क सूची');
  String get couldNotLoadRecall =>
      _t('Could not load recall list', 'पुनः सम्पर्क सूची लोड गर्न सकिएन');
  String get recallLoadError =>
      _t('Unable to load the recall list. Please try again.', 'पुनः सम्पर्क सूची लोड गर्न सकिएन। फेरि प्रयास गर्नुहोस्।');
  String get allCaughtUp => _t('All caught up', 'सबै अद्यावधिक छ');
  String get recallEmptyMessage => _t(
    'No recall records were returned.',
    'पुनः सम्पर्कका कुनै रेकर्ड भेटिएनन्।',
  );

  String get waitlistTitle => _t('Waitlist', 'प्रतीक्षा सूची');
  String get addToWaitlist =>
      _t('Add to waitlist', 'प्रतीक्षा सूचीमा थप्नुहोस्');
  String get removeFromWaitlist =>
      _t('Remove from waitlist', 'प्रतीक्षा सूचीबाट हटाउनुहोस्');
  String get waitlistEntry => _t('Waitlist entry', 'प्रतीक्षा सूची विवरण');
  String get couldNotLoadWaitlist =>
      _t('Could not load waitlist', 'प्रतीक्षा सूची लोड गर्न सकिएन');
  String get nobodyWaiting =>
      _t('Nobody is waiting.', 'प्रतीक्षा सूचीमा कोही छैन।');
  String get waitlistEmptyMessage => _t(
    'Patients who want an earlier or particular time appear here so you can book or email an offer.',
    'चाँडो वा निश्चित समय चाहने बिरामीहरू यहाँ देखिनेछन् ताकि तपाईं बुक वा प्रस्ताव पठाउन सक्नुहोस्।',
  );
  String get visitType => _t('Visit type', 'भेट प्रकार');
  String get timeOfDay => _t('Time of day', 'दिनको समय');
  String get dateWindow => _t('Date window', 'मिति दायरा');
  String get addedLabel => _t('Added', 'थपिएको');
  String get noteUpper => _t('NOTE', 'टिप्पणी');
  String patientsWaitingUpper(int n) => isNepali
      ? '$n बिरामी प्रतीक्षामा'
      : (n == 1 ? '1 PATIENT WAITING' : '$n PATIENTS WAITING');

  String get classesTitle => _t('Classes', 'कक्षाहरू');
  String get newClass => _t('New class', 'नयाँ कक्षा');
  String get couldNotLoadClasses =>
      _t('Could not load classes', 'कक्षाहरू लोड गर्न सकिएन');
  String get noClassesTitle => _t(
    'No classes in the next four weeks.',
    'आगामी चार हप्तामा कुनै कक्षा छैन।',
  );
  String get noClassesMessage => _t(
    "Group sessions such as back school, pilates or balance. The leader's time is blocked for one-to-one visits.",
    'ब्याक स्कूल, पिलेट्स वा ब्यालेन्स जस्ता समूह सेसनहरू। प्रशिक्षकको समय व्यक्तिगत भेटका लागि रोकिन्छ।',
  );
  String get classDetails => _t('Class details', 'कक्षा विवरण');
  String get cancelClass => _t('Cancel class', 'कक्षा रद्द गर्नुहोस्');
  String get editClass => _t('Edit class', 'कक्षा सम्पादन');
  String get addPatient => _t('Add patient', 'बिरामी थप्नुहोस्');
  String get couldNotLoadRoster =>
      _t('Could not load roster', 'सहभागी सूची लोड गर्न सकिएन');
  String get noPatientsEnrolledYet =>
      _t('No patients enrolled yet', 'अहिलेसम्म कोही बिरामी भर्ना छैनन्');
  String get ledByUpper => _t('LED BY', 'प्रशिक्षक');
  String get fullLabel => _t('Full', 'भरिएको');
  String get attendedLabel => _t('Attended', 'उपस्थित');
  String upcomingClassesUpper(int n) => isNepali
      ? '$n आगामी कक्षा'
      : (n == 1 ? '1 UPCOMING CLASS' : '$n UPCOMING CLASSES');

  // ---------------------------------------------------------------------------
  // Quick Actions & Host/Modal gaps
  // ---------------------------------------------------------------------------
  String get noActionsAvailable =>
      _t('No actions available', 'कुनै कार्य उपलब्ध छैन');
  String get qaNewPatient => _t('New Patient', 'नयाँ बिरामी');
  String get qaNewPatientSub => _t('Intake & Register', 'दर्ता र विवरण');
  String get qaBookSlot => _t('Book Slot', 'समय बुक');
  String get qaBookSlotSub => _t('Schedule visit', 'भेट तय गर्नुहोस्');
  String get qaEnquiries => _t('Enquiries', 'सोधपुछ');
  String get qaEnquiriesSub => _t('Website leads', 'वेबसाइट सन्देश');
  String get qaRecallList => _t('Recall list', 'पुनः सम्पर्क सूची');
  String get qaRecallListSub => _t('Follow-up calls', 'फलोअप कलहरू');
  String get qaWaitlist => _t('Waitlist', 'प्रतीक्षा सूची');
  String get qaWaitlistSub => _t('Queued patients', 'पर्खिरहेका बिरामी');
  String get qaClasses => _t('Classes', 'कक्षाहरू');
  String get qaClassesSub => _t('Group sessions', 'समूह सेसनहरू');

  String quickActionTitle(String id, String fallback) => switch (id) {
    'new_patient' => qaNewPatient,
    'book_slot' => qaBookSlot,
    'enquiries' => qaEnquiries,
    'recall_list' => qaRecallList,
    'waitlist' => qaWaitlist,
    'classes' => qaClasses,
    _ => fallback,
  };

  String quickActionSubtitle(String id, String fallback) => switch (id) {
    'new_patient' => qaNewPatientSub,
    'book_slot' => qaBookSlotSub,
    'enquiries' => qaEnquiriesSub,
    'recall_list' => qaRecallListSub,
    'waitlist' => qaWaitlistSub,
    'classes' => qaClassesSub,
    _ => fallback,
  };

  // Extra Day Book, Billing, Referrals, Audit Log, Patient Details gaps
  String get undo => _t('Undo', 'पूर्ववत');
  String get totalCollected => _t('Total collected', 'कुल उठेको रकम');
  String get duesCollectedEarlier =>
      _t('Dues collected (earlier bills)', 'उठेको पुरानो बाँकी');
  String get duesCreatedToday =>
      _t('Dues created today', 'आज सिर्जना भएको बाँकी');
  String get addLabel => _t('Add', 'थप्नुहोस्');
  String get noCollectionDataLoaded =>
      _t('No collection data loaded.', 'कुनै संकलन डेटा लोड छैन।');
  String get noExpensesOnDay =>
      _t('No expenses on this day.', 'यस दिन कुनै खर्च छैन।');
  String get collectionWholeDayNote => _t(
    'Whole day. Paying from an advance is not new money and is left out.',
    'पूरा दिन। अग्रिम रकमबाट भएको भुक्तानी नयाँ रकम नभएकोले समावेश छैन।',
  );
  String get shareDiagnosis => _t('Diagnosis', 'निदान');
  String get shareTreatmentPlan => _t(
    'Treatment plan summary (frequency, goals, precautions)',
    'उपचार योजना सारांश (आवृत्ति, लक्ष्य, सावधानी)',
  );
  String get shareProgressCharts => _t(
    'Progress charts (pain, outcome scores)',
    'प्रगति चार्ट (दुखाइ, नतिजा स्कोर)',
  );
  String get shareAttendance => _t(
    'Attendance (sessions attended, last and next visit)',
    'हाजिरी (लिएका सेसन, पछिल्लो र अर्को भेट)',
  );
  String get shareDischargeSummary =>
      _t('Discharge summary', 'डिस्चार्ज सारांश');
  String get shareMonthlyEmail => _t(
    "Email each doctor a summary of last month's referrals early in every Nepali month (free)",
    'प्रत्येक नेपाली महिनाको सुरुमा डाक्टरलाई अघिल्लो महिनाको रेफरल सारांश इमेल गर्नुहोस् (निःशुल्क)',
  );
  String get progressReportEveryLabel => _t(
    'Send a progress report every ... sessions',
    'प्रत्येक ... सेसनमा प्रगति रिपोर्ट पठाउनुहोस्',
  );
  String get markDroppedAfterLabel => _t(
    'Mark dropped after ... days without a visit',
    '... दिनसम्म नआए छोडेको मान्नुहोस्',
  );
  String get contactAndAddress =>
      _t('Contact & address', 'सम्पर्क र ठेगाना');
  String get alternatePhone => _t('Alternate phone', 'वैकल्पिक फोन');
  String get dateOfBirth => _t('Date of birth', 'जन्म मिति');
  String get addressLabel => _t('Address', 'ठेगाना');
  String get emergencyContact =>
      _t('Emergency contact', 'आपतकालीन सम्पर्क');
  String get relationLabel => _t('Relation', 'नाता');
  String get assignedPhysio =>
      _t('Assigned physio', 'तोकिएको फिजियो');
  String get referredSource => _t('Referred source', 'स्रोत');
  String get referringDoctor =>
      _t('Referring doctor', 'रेफर गर्ने डाक्टर');
  String get otherDetails => _t('Other details', 'अन्य विवरण');
  String get occupationLabel => _t('Occupation', 'पेशा');
  String get citizenshipNoLabel => _t('Citizenship no.', 'नागरिकता नं.');
  String get bloodGroupLabel => _t('Blood group', 'रक्त समूह');
  String get maritalStatusLabel => _t('Marital status', 'वैवाहिक स्थिति');
  String get notesLabel => _t('Notes', 'टिप्पणी');
  String get consentLabel => _t('Consent', 'सहमति');
  String get givenLabel => _t('Given', 'दिइएको');
  String get noLabel => _t('No', 'छैन');
  String get copiedLabel => _t('Copied', 'कपी भयो');
  String get ipAddressLabel => _t('IP address', 'IP ठेगाना');
  String get deviceLabel => _t('Device', 'उपकरण');
  String get recordLabel => _t('Record', 'रेकर्ड');
  String get deleteDraftCampaign =>
      _t('Delete draft campaign', 'ड्राफ्ट अभियान मेटाउनुहोस्');
  String get campaignDeleted => _t('Campaign deleted.', 'अभियान मेटाइयो।');
  String get unableToDeleteCampaign =>
      _t('Unable to delete campaign.', 'अभियान मेटाउन सकिएन।');
  String get unableToUpdateStatus => _t(
    'Unable to update appointment status.',
    'अपोइन्टमेन्ट अवस्था अपडेट गर्न सकिएन।',
  );
  String get noPhysiosAvailable =>
      _t('No physiotherapists available', 'कुनै फिजियोथेरापिस्ट उपलब्ध छैन');
  String weekdayShort(int index) => switch (index) {
    0 => _t('Mon', 'सोम'),
    1 => _t('Tue', 'मङ्गल'),
    2 => _t('Wed', 'बुध'),
    3 => _t('Thu', 'बिहि'),
    4 => _t('Fri', 'शुक्र'),
    5 => _t('Sat', 'शनि'),
    _ => _t('Sun', 'आइत'),
  };
  String get nonTaxable => _t('Non-taxable', 'कर नलाग्ने');
  String get taxable => _t('Taxable', 'कर लाग्ने');
}
