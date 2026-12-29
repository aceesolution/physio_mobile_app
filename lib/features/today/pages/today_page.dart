import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../widgets/today_app_bar.dart';
import '../widgets/today_kpi_grid.dart';
import '../widgets/today_loading_skeleton.dart';
import '../widgets/today_queue_section.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({
    required this.onRefresh,
    this.clinicTitle = 'CTC Physiotherapy',
    this.queueSectionTitle = 'Queue & Appointments',
    this.searchHint = 'Search patient, ID, or condition...',
    this.kpiAppointmentsTitle = 'Appointments Today',
    this.kpiNewPatientsTitle = 'New Patients',
    this.kpiCollectedTitle = 'Collected Today',
    this.kpiPendingDuesTitle = 'Pending Dues',
    this.currencySymbol = 'Rs.',
    this.emptyTitle = 'No appointments',
    this.emptyMessage = 'Appointments will appear here once loaded.',
    this.emptyActionLabel,
    this.errorTitle = 'Could not load queue',
    this.errorRetryLabel = 'Retry',
    this.branchSelectorSemanticLabel,
    this.notificationsTooltip = 'Notifications',
    this.profileSemanticLabel,
    this.clearSearchTooltip = 'Clear search',
    this.bsDate = '',
    this.adDate,
    this.branchName,
    this.userName,
    this.userImageUrl,
    this.hasUnreadNotifications = false,
    this.unreadNotificationCount,
    this.appointmentsCountText,
    this.appointmentsSubtext,
    this.newPatientsCountText,
    this.newPatientsSubtext,
    this.collectedAmount,
    this.collectedSubtext,
    this.pendingDuesAmount,
    this.pendingDuesSubtext,
    this.isNewPatientsPositive = true,
    this.filterOptions = const <AppChipOption<String>>[],
    this.selectedFilterId,
    this.onFilterChanged,
    this.queueSections = const <Widget>[],
    this.searchController,
    this.searchQuery,
    this.isSearchLoading = false,
    this.isLoading = false,
    this.errorMessage,
    this.banner,
    this.onBranchTap,
    this.onNotificationsTap,
    this.onProfileTap,
    this.onAppointmentsKpiTap,
    this.onNewPatientsKpiTap,
    this.onCollectedKpiTap,
    this.onPendingDuesKpiTap,
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.onClearSearch,
    this.onRetry,
    this.onEmptyAction,
    super.key,
  });

  final String clinicTitle;
  final String queueSectionTitle;
  final String searchHint;
  final String kpiAppointmentsTitle;
  final String kpiNewPatientsTitle;
  final String kpiCollectedTitle;
  final String kpiPendingDuesTitle;
  final String currencySymbol;
  final String emptyTitle;
  final String? emptyMessage;
  final String? emptyActionLabel;
  final String errorTitle;
  final String? errorRetryLabel;
  final String? branchSelectorSemanticLabel;
  final String? notificationsTooltip;
  final String? profileSemanticLabel;
  final String? clearSearchTooltip;
  final String bsDate;
  final String? adDate;
  final String? branchName;
  final String? userName;
  final String? userImageUrl;
  final bool hasUnreadNotifications;
  final int? unreadNotificationCount;
  final String? appointmentsCountText;
  final String? appointmentsSubtext;
  final String? newPatientsCountText;
  final String? newPatientsSubtext;
  final num? collectedAmount;
  final String? collectedSubtext;
  final num? pendingDuesAmount;
  final String? pendingDuesSubtext;
  final bool isNewPatientsPositive;
  final List<AppChipOption<String>> filterOptions;
  final String? selectedFilterId;
  final ValueChanged<String>? onFilterChanged;
  final List<Widget> queueSections;
  final RefreshCallback onRefresh;
  final TextEditingController? searchController;
  final String? searchQuery;
  final bool isSearchLoading;
  final bool isLoading;
  final String? errorMessage;
  final Widget? banner;
  final VoidCallback? onBranchTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onAppointmentsKpiTap;
  final VoidCallback? onNewPatientsKpiTap;
  final VoidCallback? onCollectedKpiTap;
  final VoidCallback? onPendingDuesKpiTap;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSearchSubmitted;
  final VoidCallback? onClearSearch;
  final VoidCallback? onRetry;
  final VoidCallback? onEmptyAction;

  bool get _hasKpiData =>
      appointmentsCountText != null ||
      newPatientsCountText != null ||
      collectedAmount != null ||
      pendingDuesAmount != null;

  bool get _hasDate =>
      bsDate.trim().isNotEmpty || (adDate != null && adDate!.trim().isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return AppScaffold(
      usePagePadding: false,
      banner: banner,
      appBar: TodayAppBar(
        clinicTitle: clinicTitle,
        branchName: branchName,
        branchSelectorSemanticLabel: branchSelectorSemanticLabel,
        userName: userName,
        userImageUrl: userImageUrl,
        profileSemanticLabel: profileSemanticLabel,
        notificationsTooltip: notificationsTooltip,
        hasUnreadNotifications: hasUnreadNotifications,
        unreadNotificationCount: unreadNotificationCount,
        onBranchTap: onBranchTap,
        onNotificationsTap: onNotificationsTap,
        onProfileTap: onProfileTap,
      ),
      body: RefreshIndicator(
        color: colors.brandPrimary,
        backgroundColor: colors.surface,
        onRefresh: onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(
            top: AppSpacing.s16,
            bottom: AppSpacing.s24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (_hasDate) ...<Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageMargin,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s12,
                        vertical: AppSpacing.s4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                        border: Border.all(color: colors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 13,
                            color: colors.textSecondary,
                          ),
                          const SizedBox(width: AppSpacing.s8),
                          Flexible(
                            child: DualDateText(
                              bsDate: bsDate,
                              adDate: adDate,
                              layout: DualDateLayout.inline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
              ],
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: isLoading
                    ? const Padding(
                        key: ValueKey<String>('loading'),
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.pageMargin,
                        ),
                        child: TodayLoadingSkeleton(),
                      )
                    : (errorMessage != null && !_hasKpiData)
                    ? Padding(
                        key: const ValueKey<String>('error'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.pageMargin,
                        ),
                        child: ErrorView(
                          title: errorTitle,
                          message: errorMessage,
                          retryLabel: errorRetryLabel,
                          onRetry: onRetry,
                        ),
                      )
                    : Column(
                        key: const ValueKey<String>('content'),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          if (_hasKpiData) ...<Widget>[
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.pageMargin,
                              ),
                              child: TodayKpiGrid(
                                appointmentsTitle: kpiAppointmentsTitle,
                                newPatientsTitle: kpiNewPatientsTitle,
                                collectedTitle: kpiCollectedTitle,
                                pendingDuesTitle: kpiPendingDuesTitle,
                                currencySymbol: currencySymbol,
                                appointmentsCountText:
                                    appointmentsCountText ?? '',
                                appointmentsSubtext: appointmentsSubtext ?? '',
                                newPatientsCountText:
                                    newPatientsCountText ?? '',
                                newPatientsSubtext: newPatientsSubtext ?? '',
                                collectedAmount: collectedAmount ?? 0,
                                collectedSubtext: collectedSubtext ?? '',
                                pendingDuesAmount: pendingDuesAmount ?? 0,
                                pendingDuesSubtext: pendingDuesSubtext ?? '',
                                isNewPatientsPositive: isNewPatientsPositive,
                                onAppointmentsTap: onAppointmentsKpiTap,
                                onNewPatientsTap: onNewPatientsKpiTap,
                                onCollectedTap: onCollectedKpiTap,
                                onPendingDuesTap: onPendingDuesKpiTap,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s24),
                          ],
                          TodayQueueSection(
                            queueSectionTitle: queueSectionTitle,
                            searchHint: searchHint,
                            clearSearchTooltip: clearSearchTooltip,
                            emptyTitle: emptyTitle,
                            emptyMessage: emptyMessage,
                            emptyActionLabel: emptyActionLabel,
                            errorTitle: errorTitle,
                            errorRetryLabel: errorRetryLabel,
                            filterOptions: filterOptions,
                            selectedFilterId: selectedFilterId,
                            onFilterChanged: onFilterChanged,
                            queueSections: queueSections,
                            searchController: searchController,
                            searchQuery: searchQuery,
                            isSearchLoading: isSearchLoading,
                            errorMessage: errorMessage,
                            onSearchChanged: onSearchChanged,
                            onSearchSubmitted: onSearchSubmitted,
                            onClearSearch: onClearSearch,
                            onRetry: onRetry,
                            onEmptyAction: onEmptyAction,
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
