import 'package:flutter/material.dart';

import '../../../app/localization/app_strings.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../data/referrals_view_models.dart';
import '../widgets/add_referral_sheet.dart';
import '../widgets/create_doctor_portal_sheet.dart';
import '../widgets/referrals_doctors_tab.dart';
import '../widgets/referrals_list_tab.dart';
import '../widgets/referrals_sharing_tab.dart';
import '../widgets/referrals_top_tab.dart';

export '../data/referrals_view_models.dart';

/// Pure presentation Referrals hub screen featuring four tabs:
/// `Referrals`, `Doctors`, `Top referrers`, and `Sharing`.
///
/// Zero static/mock records and zero API calls — all data and callbacks are
/// provided by the caller.
class ReferralsPage extends StatefulWidget {
  const ReferralsPage({
    this.title = 'Referrals',
    this.subtitle =
        'Patients referred by doctors. Doctors send them online from the doctor portal or with a printed slip.',
    this.initialTab = ReferralsTab.referrals,
    this.filterOptions = defaultFilterOptions,
    this.selectedFilterId = 'new',
    this.onFilterChanged,
    this.referrals = const <ReferralListItem>[],
    this.doctors = const <ReferralDoctorItem>[],
    this.topReferrers = const <TopReferrerItem>[],
    this.monthOptions = const <AppDropdownOption<String>>[],
    this.selectedMonthId,
    this.yearOptions = const <AppDropdownOption<String>>[],
    this.selectedYearId,
    this.onMonthChanged,
    this.onYearChanged,
    this.sharingSettings,
    this.smsLanguageOptions = const <AppDropdownOption<String>>[],
    this.smsTemplates = ReferralsSharingTab.defaultSmsTemplateGroups,
    this.genderOptions = const <AppDropdownOption<String>>[],
    this.currencySymbol = 'Rs.',
    this.isLoading = false,
    this.isSavingSettings = false,
    this.errorMessage,
    this.onRetry,
    this.onRefresh,
    this.onReferralSearchChanged,
    this.onDoctorSearchChanged,
    this.onReferralTap,
    this.onDoctorTap,
    this.onFestivalGreetingTap,
    this.onAddDoctorTap,
    this.onAddReferralTap,
    this.onAddReferralSubmit,
    this.onCreateDoctorPortalSubmit,
    this.onGeneratePortalPassword,
    this.onSaveSharingSettings,
    this.onSaveSmsTemplate,
    super.key,
  });

  static const List<ReferralFilterOption> defaultFilterOptions =
      <ReferralFilterOption>[
        ReferralFilterOption(id: 'new', label: 'New'),
        ReferralFilterOption(id: 'booked', label: 'Booked'),
        ReferralFilterOption(id: 'in_treatment', label: 'In treatment'),
        ReferralFilterOption(id: 'all', label: 'All'),
        ReferralFilterOption(id: 'unread', label: 'Unread messages'),
      ];

  final String title;
  final String subtitle;
  final ReferralsTab initialTab;
  final List<ReferralFilterOption> filterOptions;
  final String selectedFilterId;
  final ValueChanged<String>? onFilterChanged;
  final List<ReferralListItem> referrals;
  final List<ReferralDoctorItem> doctors;
  final List<TopReferrerItem> topReferrers;
  final List<AppDropdownOption<String>> monthOptions;
  final String? selectedMonthId;
  final List<AppDropdownOption<String>> yearOptions;
  final String? selectedYearId;
  final ValueChanged<String?>? onMonthChanged;
  final ValueChanged<String?>? onYearChanged;
  final ReferralSharingSettings? sharingSettings;
  final List<AppDropdownOption<String>> smsLanguageOptions;
  final List<ReferralSmsTemplateGroup> smsTemplates;
  final List<AppDropdownOption<String>> genderOptions;
  final String currencySymbol;
  final bool isLoading;
  final bool isSavingSettings;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;
  final ValueChanged<String>? onReferralSearchChanged;
  final ValueChanged<String>? onDoctorSearchChanged;
  final ValueChanged<ReferralListItem>? onReferralTap;
  final ValueChanged<ReferralDoctorItem>? onDoctorTap;
  final VoidCallback? onFestivalGreetingTap;
  final VoidCallback? onAddDoctorTap;
  final VoidCallback? onAddReferralTap;
  final ValueChanged<AddReferralFormData>? onAddReferralSubmit;
  final ValueChanged<CreateDoctorPortalFormData>? onCreateDoctorPortalSubmit;
  final String Function()? onGeneratePortalPassword;
  final ValueChanged<ReferralSharingSettings>? onSaveSharingSettings;
  final ValueChanged<ReferralSmsTemplateSavePayload>? onSaveSmsTemplate;

  @override
  State<ReferralsPage> createState() => _ReferralsPageState();
}

class _ReferralsPageState extends State<ReferralsPage> {
  final TextEditingController _referralSearchController = TextEditingController();
  final TextEditingController _doctorSearchController = TextEditingController();
  late String _selectedFilterId;
  late ReferralsTab _activeTab;
  late final PageController _pageController;
  bool _animatingToTab = false;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    _pageController = PageController(initialPage: widget.initialTab.index);
    _selectedFilterId = widget.selectedFilterId;
  }

  @override
  void didUpdateWidget(covariant ReferralsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedFilterId != widget.selectedFilterId) {
      _selectedFilterId = widget.selectedFilterId;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _referralSearchController.dispose();
    _doctorSearchController.dispose();
    super.dispose();
  }

  Future<void> _animatePage(int index) async {
    _animatingToTab = true;
    try {
      await _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    } finally {
      _animatingToTab = false;
    }
  }

  void _selectTab(ReferralsTab tab) {
    if (tab == _activeTab) return;
    setState(() => _activeTab = tab);
    if (_pageController.hasClients) {
      _animatePage(tab.index);
    }
  }

  void _handlePageChanged(int index) {
    if (_animatingToTab) return;
    final tab = ReferralsTab.values[index];
    if (tab == _activeTab) return;
    setState(() => _activeTab = tab);
  }

  Future<void> _handleRefresh() async {
    await widget.onRefresh?.call();
  }

  Future<void> _openCreateDoctorPortalSheet() async {
    final result = await CreateDoctorPortalSheet.show(
      context,
      onGeneratePassword: widget.onGeneratePortalPassword,
    );
    if (!mounted || result == null) return;
    widget.onCreateDoctorPortalSubmit?.call(result);
  }

  Future<void> _openAddReferralSheet() async {
    final result = await AddReferralSheet.show(
      context,
      doctors: widget.doctors,
      genderOptions: widget.genderOptions,
      onCreateDoctorPortal: _openCreateDoctorPortalSheet,
    );
    if (!mounted || result == null) return;
    widget.onAddReferralSubmit?.call(result);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = AppStrings.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final scrollableTabs = screenWidth < 400 || textScale > 1.1;

    final localizedFilters = widget.filterOptions.map((option) {
      final label = switch (option.id) {
        'new' when option.label == 'New' => s.referralFilterNew,
        'booked' when option.label == 'Booked' => s.referralFilterBooked,
        'in_treatment' when option.label == 'In treatment' =>
          s.referralFilterInTreatment,
        'all' when option.label == 'All' => s.all,
        'unread' when option.label == 'Unread messages' =>
          s.referralFilterUnread,
        _ => option.label,
      };
      return ReferralFilterOption(id: option.id, label: label);
    }).toList(growable: false);

    return AppScaffold(
      usePagePadding: false,
      appBar: AppAppBar(
        title: widget.title == 'Referrals' ? s.referralsTitle : widget.title,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (widget.subtitle.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.s12,
                AppSpacing.pageMargin,
                AppSpacing.s8,
              ),
              child: Text(
                widget.subtitle.startsWith('Patients referred by doctors')
                    ? s.referralsSubtitle
                    : widget.subtitle,
                style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: colors.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.s8,
              AppSpacing.pageMargin,
              AppSpacing.s8,
            ),
            child: AppSegmentedButton<ReferralsTab>(
              isScrollable: scrollableTabs,
              selectedValue: _activeTab,
              onChanged: _selectTab,
              options: <AppSegmentOption<ReferralsTab>>[
                AppSegmentOption<ReferralsTab>(
                  value: ReferralsTab.referrals,
                  label: s.tabReferrals,
                ),
                AppSegmentOption<ReferralsTab>(
                  value: ReferralsTab.doctors,
                  label: s.tabDoctors,
                ),
                AppSegmentOption<ReferralsTab>(
                  value: ReferralsTab.topReferrers,
                  label: s.tabTopReferrers,
                ),
                AppSegmentOption<ReferralsTab>(
                  value: ReferralsTab.sharing,
                  label: s.tabSharing,
                ),
              ],
            ),
          ),
          Expanded(
            child: widget.isLoading
                ? const SingleChildScrollView(
                    padding: EdgeInsets.all(AppSpacing.pageMargin),
                    child: Column(
                      children: <Widget>[
                        SkeletonBox(width: double.infinity, height: 48),
                        AppGap.s12(),
                        SkeletonBox(width: double.infinity, height: 120),
                        AppGap.s12(),
                        SkeletonBox(width: double.infinity, height: 120),
                      ],
                    ),
                  )
                : widget.errorMessage != null
                ? SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.pageMargin),
                    child: ErrorView(
                      title: s.couldNotLoadReferrals,
                      message: widget.errorMessage!,
                      retryLabel: s.retry,
                      onRetry: widget.onRetry,
                    ),
                  )
                : PageView(
                    controller: _pageController,
                    onPageChanged: _handlePageChanged,
                    children: <Widget>[
                      ReferralsListTab(
                        filterOptions: localizedFilters,
                        selectedFilterId: _selectedFilterId,
                        onFilterChanged: (id) {
                          setState(() => _selectedFilterId = id);
                          widget.onFilterChanged?.call(id);
                        },
                        referrals: widget.referrals,
                        searchController: _referralSearchController,
                        onSearchChanged: widget.onReferralSearchChanged,
                        onClearSearch: () {
                          _referralSearchController.clear();
                          widget.onReferralSearchChanged?.call('');
                        },
                        onAddReferralTap:
                            widget.onAddReferralTap ?? _openAddReferralSheet,
                        onReferralTap: widget.onReferralTap,
                        onRefresh: _handleRefresh,
                      ),
                      ReferralsDoctorsTab(
                        doctors: widget.doctors,
                        searchController: _doctorSearchController,
                        onSearchChanged: widget.onDoctorSearchChanged,
                        onClearSearch: () {
                          _doctorSearchController.clear();
                          widget.onDoctorSearchChanged?.call('');
                        },
                        onFestivalGreetingTap: widget.onFestivalGreetingTap,
                        onAddDoctorTap: widget.onAddDoctorTap,
                        onCreateDoctorPortalTap: _openCreateDoctorPortalSheet,
                        onDoctorTap: widget.onDoctorTap,
                        onRefresh: _handleRefresh,
                      ),
                      ReferralsTopTab(
                        monthOptions: widget.monthOptions,
                        selectedMonthId: widget.selectedMonthId,
                        yearOptions: widget.yearOptions,
                        selectedYearId: widget.selectedYearId,
                        onMonthChanged: widget.onMonthChanged,
                        onYearChanged: widget.onYearChanged,
                        topReferrers: widget.topReferrers,
                        currencySymbol: widget.currencySymbol,
                        onRefresh: _handleRefresh,
                      ),
                      ReferralsSharingTab(
                        settings: widget.sharingSettings,
                        smsLanguageOptions: widget.smsLanguageOptions,
                        smsTemplates: widget.smsTemplates,
                        isSavingSettings: widget.isSavingSettings,
                        onSaveSharingSettings: widget.onSaveSharingSettings,
                        onSaveSmsTemplate: widget.onSaveSmsTemplate,
                        onRefresh: _handleRefresh,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
