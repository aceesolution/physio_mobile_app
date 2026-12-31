import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';
import '../data/referrals_api_service.dart';
import '../data/referrals_model.dart';
import '../pages/referrals_page.dart';
import 'add_referral_sheet.dart';
import 'create_doctor_portal_sheet.dart';
import 'doctor_form_sheet.dart';
import 'festival_greeting_sheet.dart';
import 'referral_detail_sheet.dart';

class ReferralsHost extends StatefulWidget {
  const ReferralsHost({this.apiService, super.key});

  final ReferralsApiService? apiService;

  @override
  State<ReferralsHost> createState() => _ReferralsHostState();
}

class _ReferralsHostState extends State<ReferralsHost> {
  static const List<AppDropdownOption<String>> _kGenderOptions =
      <AppDropdownOption<String>>[
        AppDropdownOption<String>(value: 'male', label: 'Male'),
        AppDropdownOption<String>(value: 'female', label: 'Female'),
        AppDropdownOption<String>(value: 'other', label: 'Other'),
      ];

  static const List<AppDropdownOption<String>> _kBsMonthOptions =
      <AppDropdownOption<String>>[
        AppDropdownOption<String>(value: '1', label: 'Baisakh'),
        AppDropdownOption<String>(value: '2', label: 'Jestha'),
        AppDropdownOption<String>(value: '3', label: 'Ashadh'),
        AppDropdownOption<String>(value: '4', label: 'Shrawan'),
        AppDropdownOption<String>(value: '5', label: 'Bhadra'),
        AppDropdownOption<String>(value: '6', label: 'Ashwin'),
        AppDropdownOption<String>(value: '7', label: 'Kartik'),
        AppDropdownOption<String>(value: '8', label: 'Mangsir'),
        AppDropdownOption<String>(value: '9', label: 'Poush'),
        AppDropdownOption<String>(value: '10', label: 'Magh'),
        AppDropdownOption<String>(value: '11', label: 'Falgun'),
        AppDropdownOption<String>(value: '12', label: 'Chaitra'),
      ];

  static const String _kPasswordChars =
      'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789';

  late final ReferralsApiService _apiService;
  final Debouncer _searchDebouncer = Debouncer(
    duration: const Duration(milliseconds: 300),
  );
  final Debouncer _doctorSearchDebouncer = Debouncer(
    duration: const Duration(milliseconds: 300),
  );

  List<ReferralModel> _referrals = const <ReferralModel>[];
  List<ReferralDoctorModel> _doctors = const <ReferralDoctorModel>[];
  ReferralReportModel? _report;
  ReferralSettingsModel? _sharingSettings;
  List<NotificationTemplateModel> _notificationTemplates =
      const <NotificationTemplateModel>[];
  bool _isSavingSettings = false;
  int? _selectedMonth;
  int? _selectedYear;
  String _selectedFilterId = 'new';
  String _searchQuery = '';
  String _doctorSearchQuery = '';
  bool _isLoading = true;
  String? _errorMessage;
  int _requestId = 0;
  int _doctorRequestId = 0;
  int _reportRequestId = 0;
  int _settingsRequestId = 0;
  int _templatesRequestId = 0;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? ReferralsApiService();
    _loadInitial();
  }

  @override
  void dispose() {
    _searchDebouncer.dispose();
    _doctorSearchDebouncer.dispose();
    super.dispose();
  }

  String _generatePassword() {
    final rng = Random.secure();
    return List<String>.generate(
      12,
      (_) => _kPasswordChars[rng.nextInt(_kPasswordChars.length)],
    ).join();
  }

  Future<void> _loadInitial() async {
    await Future.wait<void>(<Future<void>>[
      _loadReferrals(),
      _loadDoctors(showErrors: false),
      _loadReport(showErrors: false),
      _loadSharingSettings(showErrors: false),
      _loadNotificationTemplates(showErrors: false),
    ]);
  }

  Future<void> _loadSharingSettings({bool showErrors = true}) async {
    final requestId = ++_settingsRequestId;
    try {
      final fetched = await _apiService.fetchReferralSettings();
      if (!mounted || requestId != _settingsRequestId) return;
      setState(() => _sharingSettings = fetched);
    } on ApiException catch (error) {
      if (!mounted || requestId != _settingsRequestId || !showErrors) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted || requestId != _settingsRequestId || !showErrors) return;
      AppSnackbar.error(context, message: 'Unable to load sharing settings.');
    }
  }

  Future<void> _loadNotificationTemplates({bool showErrors = true}) async {
    final requestId = ++_templatesRequestId;
    try {
      final fetched = await _apiService.fetchNotificationTemplates(
        group: 'doctor',
      );
      if (!mounted || requestId != _templatesRequestId) return;
      setState(() => _notificationTemplates = fetched);
    } on ApiException catch (error) {
      if (!mounted || requestId != _templatesRequestId || !showErrors) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted || requestId != _templatesRequestId || !showErrors) return;
      AppSnackbar.error(context, message: 'Unable to load SMS templates.');
    }
  }

  Future<void> _handleSaveSharingSettings(
    ReferralSharingSettings draft,
  ) async {
    if (_isSavingSettings) return;
    setState(() => _isSavingSettings = true);
    try {
      final updated = await _apiService.updateReferralSettings(
        shareDiagnosis: draft.shareDiagnosis,
        sharePlan: draft.shareTreatmentPlan,
        shareProgress: draft.shareProgressCharts,
        shareAttendance: draft.shareAttendance,
        shareDischarge: draft.shareDischargeSummary,
        progressEvery: draft.progressReportEverySessions,
        dropAfterDays: draft.markDroppedAfterDays,
        smsDoctors: draft.sendSmsToDoctors,
        smsLanguage: draft.smsLanguageId,
        monthlyEmail: draft.emailMonthlySummary,
      );
      if (!mounted) return;
      setState(() {
        _sharingSettings = updated;
        _isSavingSettings = false;
      });
      AppSnackbar.success(context, message: 'Sharing settings saved.');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isSavingSettings = false);
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSavingSettings = false);
      AppSnackbar.error(context, message: 'Unable to save sharing settings.');
    }
  }

  Future<void> _handleSaveSmsTemplate(
    ReferralSmsTemplateSavePayload payload,
  ) async {
    try {
      final updated = await _apiService.updateNotificationTemplate(
        id: payload.variantId,
        body: payload.body,
        active: payload.enabled,
      );
      if (!mounted) return;
      setState(() {
        _notificationTemplates = _notificationTemplates
            .map((t) => t.id == updated.id ? updated : t)
            .toList(growable: false);
      });
      AppSnackbar.success(context, message: 'SMS wording saved.');
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, message: 'Unable to save SMS wording.');
    }
  }

  static String _languageLabel(String code) => switch (code.toLowerCase()) {
    'en' => 'English',
    'ne' => 'Nepali',
    _ => code.toUpperCase(),
  };

  List<AppDropdownOption<String>> _buildSmsLanguageOptions() {
    final codes = <String>{};
    for (final template in _notificationTemplates) {
      if (template.lang.isNotEmpty) codes.add(template.lang);
    }
    final activeLang = _sharingSettings?.smsLanguage ?? '';
    if (activeLang.isNotEmpty) codes.add(activeLang);

    return codes
        .map(
          (code) => AppDropdownOption<String>(
            value: code,
            label: _languageLabel(code),
          ),
        )
        .toList(growable: false);
  }

  ReferralSharingSettings? _mapSharingSettings() {
    final settings = _sharingSettings;
    if (settings == null) return null;
    return ReferralSharingSettings(
      shareDiagnosis: settings.shareDiagnosis,
      shareTreatmentPlan: settings.sharePlan,
      shareProgressCharts: settings.shareProgress,
      shareAttendance: settings.shareAttendance,
      shareDischargeSummary: settings.shareDischarge,
      emailMonthlySummary: settings.monthlyEmail,
      progressReportEverySessions: settings.progressEvery,
      markDroppedAfterDays: settings.dropAfterDays,
      sendSmsToDoctors: settings.smsDoctors,
      smsLanguageId: settings.smsLanguage.isNotEmpty
          ? settings.smsLanguage
          : null,
    );
  }

  List<ReferralSmsTemplateGroup> _mapSmsTemplates() {
    if (_notificationTemplates.isEmpty) {
      return const <ReferralSmsTemplateGroup>[];
    }

    final grouped = <String, List<NotificationTemplateModel>>{};
    for (final template in _notificationTemplates) {
      grouped.putIfAbsent(template.key, () => <NotificationTemplateModel>[]);
      grouped[template.key]!.add(template);
    }

    return grouped.entries
        .map((entry) {
          final first = entry.value.first;
          final tokensHint = first.variables.isEmpty
              ? ''
              : 'You can use: ${first.variables.map((v) => '{$v}').join(' ')}';
          return ReferralSmsTemplateGroup(
            id: entry.key,
            title: first.label.isNotEmpty ? first.label : entry.key,
            tokensHint: tokensHint,
            variants: entry.value
                .map(
                  (t) => ReferralSmsTemplateVariant(
                    id: t.id,
                    languageLabel: _languageLabel(t.lang),
                    body: t.body,
                    enabled: t.active,
                  ),
                )
                .toList(growable: false),
          );
        })
        .toList(growable: false);
  }

  Future<void> _loadReport({bool showErrors = true}) async {
    final requestId = ++_reportRequestId;
    try {
      final fetched = await _apiService.fetchReferralReport(
        month: _selectedMonth,
        year: _selectedYear,
      );
      if (!mounted || requestId != _reportRequestId) return;
      setState(() {
        _report = fetched;
        _selectedMonth = fetched.month > 0 ? fetched.month : _selectedMonth;
        _selectedYear = fetched.year > 0 ? fetched.year : _selectedYear;
      });
    } on ApiException catch (error) {
      if (!mounted || requestId != _reportRequestId || !showErrors) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted || requestId != _reportRequestId || !showErrors) return;
      AppSnackbar.error(context, message: 'Unable to load top referrers.');
    }
  }

  void _onMonthChanged(String? value) {
    final parsed = int.tryParse(value ?? '');
    if (parsed == null || parsed == _selectedMonth) return;
    _selectedMonth = parsed;
    _loadReport();
  }

  void _onYearChanged(String? value) {
    final parsed = int.tryParse(value ?? '');
    if (parsed == null || parsed == _selectedYear) return;
    _selectedYear = parsed;
    _loadReport();
  }

  List<AppDropdownOption<String>> _buildYearOptions() {
    final centerYear = _selectedYear ?? _report?.year;
    if (centerYear == null || centerYear <= 0) {
      return const <AppDropdownOption<String>>[];
    }
    return List<AppDropdownOption<String>>.generate(4, (index) {
      final y = centerYear - 2 + index;
      return AppDropdownOption<String>(value: '$y', label: '$y');
    });
  }

  List<TopReferrerItem> _mapTopReferrers() {
    final report = _report;
    if (report == null) return const <TopReferrerItem>[];
    return report.rows
        .map(
          (row) => TopReferrerItem(
            id: row.doctor,
            doctorName: row.name,
            hospital: row.hospital,
            referralsCount: row.referred,
            cameCount: row.came,
            waitingCount: row.waiting,
            dischargedCount: row.discharged,
            droppedCount: row.dropped,
            collectedAmount: row.revenue,
          ),
        )
        .toList(growable: false);
  }

  Future<void> _loadReferrals({bool showLoader = true}) async {
    final requestId = ++_requestId;
    if (showLoader && mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    } else if (mounted) {
      setState(() => _errorMessage = null);
    }

    String? statusParam;
    String? messagesParam;
    switch (_selectedFilterId) {
      case 'new':
        statusParam = 'sent';
      case 'booked':
        statusParam = 'booked';
      case 'in_treatment':
        statusParam = 'in_treatment';
      case 'unread':
        messagesParam = 'unread';
      case 'all':
      default:
        break;
    }

    try {
      final response = await _apiService.fetchReferrals(
        status: statusParam,
        messages: messagesParam,
        q: _searchQuery,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _referrals = response.results;
        _isLoading = false;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load referrals. Please try again.';
      });
    }
  }

  Future<void> _loadDoctors({bool showErrors = true}) async {
    final requestId = ++_doctorRequestId;
    try {
      final fetched = await _apiService.fetchDoctors(q: _doctorSearchQuery);
      if (!mounted || requestId != _doctorRequestId) return;
      setState(() => _doctors = fetched);
    } on ApiException catch (error) {
      if (!mounted || requestId != _doctorRequestId || !showErrors) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted || requestId != _doctorRequestId || !showErrors) return;
      AppSnackbar.error(context, message: 'Unable to load doctors.');
    }
  }

  void _onFilterChanged(String filterId) {
    if (filterId == _selectedFilterId) return;
    _selectedFilterId = filterId;
    _loadReferrals();
  }

  void _onSearchChanged(String query) {
    _searchQuery = query;
    _searchDebouncer.run(() => _loadReferrals(showLoader: false));
  }

  void _onDoctorSearchChanged(String query) {
    _doctorSearchQuery = query;
    _doctorSearchDebouncer.run(() => _loadDoctors());
  }

  Future<void> _openAddReferral() async {
    final formData = await AddReferralSheet.show(
      context,
      apiService: _apiService,
      genderOptions: _kGenderOptions,
      onCreateDoctorPortal: () async {
        final portal = await CreateDoctorPortalSheet.show(
          context,
          onGeneratePassword: _generatePassword,
        );
        if (portal != null && mounted) {
          await _handleCreateDoctorPortal(portal);
        }
      },
    );
    if (formData == null || !mounted) return;

    try {
      final created = await _apiService.createReferral(
        doctorId: formData.doctorId,
        patientName: formData.patientName,
        phone: formData.mobile,
        age: formData.age,
        gender: formData.gender,
        diagnosis: formData.diagnosis,
        precautions: formData.precautions,
        notes: formData.notes,
      );
      if (!mounted) return;
      final label = created.code.isNotEmpty
          ? 'Referral ${created.code} added.'
          : 'Referral added.';
      AppSnackbar.success(context, message: label);
      await Future.wait<void>(<Future<void>>[
        _loadReferrals(showLoader: false),
        _loadDoctors(showErrors: false),
      ]);
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, message: 'Unable to add referral.');
    }
  }

  Future<void> _openReferralDetail(ReferralListItem item) async {
    final match = _referrals.where((r) => r.id == item.id).firstOrNull;
    if (match == null) return;

    await ReferralDetailSheet.show(
      context,
      initial: match,
      apiService: _apiService,
      onStatusUpdated: (_) => _loadReferrals(showLoader: false),
    );
  }

  Future<void> _openAddDoctor() async {
    final created = await DoctorFormSheet.show(
      context,
      apiService: _apiService,
    );
    if (created == null || !mounted) return;
    AppSnackbar.success(context, message: 'Doctor "${created.name}" added.');
    await _loadDoctors(showErrors: false);
  }

  Future<void> _openEditDoctor(ReferralDoctorItem item) async {
    final match = _doctors.where((d) => d.id == item.id).firstOrNull;
    if (match == null) return;

    final updated = await DoctorFormSheet.show(
      context,
      apiService: _apiService,
      initialDoctor: match,
    );
    if (updated == null || !mounted) return;
    final message = updated.isDisabled
        ? 'Doctor "${updated.name}" disabled.'
        : 'Doctor "${updated.name}" updated.';
    AppSnackbar.success(context, message: message);
    await _loadDoctors(showErrors: false);
  }

  Future<void> _handleCreateDoctorPortal(
    CreateDoctorPortalFormData data,
  ) async {
    try {
      final created = await _apiService.createDoctorPortal(
        name: data.name,
        email: data.email,
        password: data.password,
        nmcNumber: data.nmcNumber,
        phone: data.mobile,
        specialty: data.specialty,
        hospital: data.hospital,
      );
      if (!mounted) return;
      AppSnackbar.success(
        context,
        message: 'Portal created for "${created.name}".',
      );
      await _loadDoctors(showErrors: false);
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, message: 'Unable to create doctor portal.');
    }
  }

  Future<void> _openFestivalGreeting() async {
    final sentResult = await FestivalGreetingSheet.show(
      context,
      apiService: _apiService,
    );
    if (sentResult == null || !mounted) return;
    AppSnackbar.success(
      context,
      message: 'Greeting sent to ${sentResult.sent} doctor(s).',
    );
  }

  List<ReferralListItem> _mapReferrals() {
    return _referrals
        .map(
          (r) => ReferralListItem(
            id: r.id,
            patientName: r.patientName,
            code: r.code,
            phone: r.phone,
            doctorName: r.doctorName,
            diagnosis: r.diagnosis,
            statusLabel: r.displayStatus,
            statusTone: r.statusTone,
            dateLabel: r.dateBs,
            unreadCount: r.unreadMessages,
          ),
        )
        .toList(growable: false);
  }

  List<ReferralDoctorItem> _mapDoctors() {
    return _doctors
        .map(
          (d) => ReferralDoctorItem(
            id: d.id,
            name: d.name,
            nmcNumber: d.nmcNumber,
            email: d.email,
            phone: d.phone,
            specialty: d.specialty,
            hospital: d.hospital,
            hasPortalAccess: d.status.toLowerCase() == 'active',
            statusLabel: d.displayStatus,
            statusTone: d.statusTone,
            referralsCount: d.referrals,
            visitedCount: d.visited,
            revenueAmount: d.revenue,
          ),
        )
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    return ReferralsPage(
      selectedFilterId: _selectedFilterId,
      onFilterChanged: _onFilterChanged,
      onReferralSearchChanged: _onSearchChanged,
      onDoctorSearchChanged: _onDoctorSearchChanged,
      referrals: _mapReferrals(),
      doctors: _mapDoctors(),
      topReferrers: _mapTopReferrers(),
      monthOptions: _kBsMonthOptions,
      selectedMonthId: _selectedMonth?.toString(),
      yearOptions: _buildYearOptions(),
      selectedYearId: _selectedYear?.toString(),
      onMonthChanged: _onMonthChanged,
      onYearChanged: _onYearChanged,
      sharingSettings: _mapSharingSettings(),
      smsLanguageOptions: _buildSmsLanguageOptions(),
      smsTemplates: _mapSmsTemplates(),
      isSavingSettings: _isSavingSettings,
      onSaveSharingSettings: _handleSaveSharingSettings,
      onSaveSmsTemplate: _handleSaveSmsTemplate,
      genderOptions: _kGenderOptions,
      isLoading: _isLoading,
      errorMessage: _errorMessage,
      onRetry: _loadInitial,
      onRefresh: () async {
        await Future.wait<void>(<Future<void>>[
          _loadReferrals(showLoader: false),
          _loadDoctors(showErrors: false),
          _loadReport(showErrors: false),
          _loadSharingSettings(showErrors: false),
          _loadNotificationTemplates(showErrors: false),
        ]);
      },
      onAddReferralTap: _openAddReferral,
      onReferralTap: _openReferralDetail,
      onAddDoctorTap: _openAddDoctor,
      onDoctorTap: _openEditDoctor,
      onFestivalGreetingTap: _openFestivalGreeting,
      onGeneratePortalPassword: _generatePassword,
      onCreateDoctorPortalSubmit: _handleCreateDoctorPortal,
    );
  }
}
