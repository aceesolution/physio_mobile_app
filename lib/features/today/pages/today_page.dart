import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../data/today_view_models.dart';
import '../widgets/today_app_bar.dart';
import '../widgets/today_kpi_grid.dart';
import '../widgets/today_loading_skeleton.dart';
import '../widgets/today_queue_section.dart';

/// Clinic staff Today dashboard screen displaying dual BS/AD date, language
/// toggle, 2x2 KPI metrics, queue search & filters, and grouped appointments.
///
/// Designed to live inside the app's bottom-navigation shell (`NavBarHost`) as
/// a pure presentation widget driven by constructor state and callbacks.
class TodayPage extends StatelessWidget {
  /// Creates a [TodayPage].
  const TodayPage({
    required this.strings,
    required this.bsDate,
    required this.branchName,
    required this.userName,
    required this.isPrimaryLanguageSelected,
    required this.onLanguageChanged,
    required this.filterOptions,
    required this.selectedFilterId,
    required this.onFilterChanged,
    required this.groups,
    required this.onRefresh,
    this.adDate,
    this.userImageUrl,
    this.hasUnreadNotifications = false,
    this.unreadNotificationCount,
    this.kpiSummary,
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
    this.onAppointmentTap,
    this.onSecondaryActionTap,
    this.onPrimaryActionTap,
    super.key,
  });

  /// Localized UI copy bundle.
  final TodayScreenStrings strings;

  /// Primary Bikram Sambat date string.
  final String bsDate;

  /// Optional secondary AD date string.
  final String? adDate;

  /// Active clinic branch display name.
  final String branchName;

  /// Logged-in staff member name used for the avatar initials.
  final String userName;

  /// Optional remote staff avatar URL.
  final String? userImageUrl;

  /// Displays an unread dot on the bell button when true and no count is set.
  final bool hasUnreadNotifications;

  /// Optional numeric unread count displayed on the bell button.
  final int? unreadNotificationCount;

  /// Whether the primary language option (`EN`) is active.
  final bool isPrimaryLanguageSelected;

  /// Called when the user switches language (`true` = primary, `false` = secondary).
  final ValueChanged<bool> onLanguageChanged;

  /// Optional KPI metrics; when null during loading, skeleton cards are shown.
  final TodayKpiSummary? kpiSummary;

  /// Horizontal filter chip options.
  final List<TodayFilterOption> filterOptions;

  /// Currently selected filter chip [TodayFilterOption.id].
  final String selectedFilterId;

  /// Called when the user selects a filter chip.
  final ValueChanged<String> onFilterChanged;

  /// Doctor-grouped queue items to display.
  final List<TodayDoctorQueueGroup> groups;

  /// Pull-to-refresh async callback.
  final RefreshCallback onRefresh;

  /// Optional search input controller.
  final TextEditingController? searchController;

  /// Initial/current search text when [searchController] is null.
  final String? searchQuery;

  /// Shows a compact loading indicator inside the search field.
  final bool isSearchLoading;

  /// Displays the loading skeleton when true.
  final bool isLoading;

  /// Non-null error message triggers [ErrorView].
  final String? errorMessage;

  /// Optional inline status banner rendered directly below the app bar.
  final Widget? banner;

  /// Called when the clinic/branch selector in the app bar is tapped.
  final VoidCallback? onBranchTap;

  /// Called when the notification bell button is tapped.
  final VoidCallback? onNotificationsTap;

  /// Called when the staff avatar button is tapped.
  final VoidCallback? onProfileTap;

  /// Optional tap callback for the Appointments Today KPI card.
  final VoidCallback? onAppointmentsKpiTap;

  /// Optional tap callback for the New Patients KPI card.
  final VoidCallback? onNewPatientsKpiTap;

  /// Optional tap callback for the Collected Today KPI card.
  final VoidCallback? onCollectedKpiTap;

  /// Optional tap callback for the Pending Dues KPI card.
  final VoidCallback? onPendingDuesKpiTap;

  /// Debounced search callback.
  final ValueChanged<String>? onSearchChanged;

  /// Immediate search submit callback.
  final ValueChanged<String>? onSearchSubmitted;

  /// Clear search callback.
  final VoidCallback? onClearSearch;

  /// Retry callback passed to [ErrorView].
  final VoidCallback? onRetry;

  /// Optional CTA callback passed to [EmptyState].
  final VoidCallback? onEmptyAction;

  /// Called when an appointment card is tapped.
  final ValueChanged<TodayQueueItem>? onAppointmentTap;

  /// Called when an appointment's secondary action button is tapped.
  final ValueChanged<TodayQueueItem>? onSecondaryActionTap;

  /// Called when an appointment's primary action button is tapped.
  final ValueChanged<TodayQueueItem>? onPrimaryActionTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return AppScaffold(
      usePagePadding: false,
      banner: banner,
      appBar: TodayAppBar(
        strings: strings,
        branchName: branchName,
        userName: userName,
        userImageUrl: userImageUrl,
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
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageMargin,
                ),
                child: _DateAndLanguageHeader(
                  bsDate: bsDate,
                  adDate: adDate,
                  strings: strings,
                  isPrimaryLanguageSelected: isPrimaryLanguageSelected,
                  onLanguageChanged: onLanguageChanged,
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageMargin,
                  ),
                  child: TodayLoadingSkeleton(),
                )
              else if (errorMessage != null && kpiSummary == null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageMargin,
                  ),
                  child: ErrorView(
                    title: strings.errorTitle,
                    message: errorMessage,
                    retryLabel: strings.errorRetryLabel,
                    onRetry: onRetry,
                  ),
                )
              else ...<Widget>[
                if (kpiSummary != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageMargin,
                    ),
                    child: TodayKpiGrid(
                      summary: kpiSummary!,
                      strings: strings,
                      onAppointmentsTap: onAppointmentsKpiTap,
                      onNewPatientsTap: onNewPatientsKpiTap,
                      onCollectedTap: onCollectedKpiTap,
                      onPendingDuesTap: onPendingDuesKpiTap,
                    ),
                  ),
                const SizedBox(height: AppSpacing.s24),
                TodayQueueSection(
                  strings: strings,
                  filterOptions: filterOptions,
                  selectedFilterId: selectedFilterId,
                  onFilterChanged: onFilterChanged,
                  groups: groups,
                  searchController: searchController,
                  searchQuery: searchQuery,
                  isSearchLoading: isSearchLoading,
                  errorMessage: errorMessage,
                  onSearchChanged: onSearchChanged,
                  onSearchSubmitted: onSearchSubmitted,
                  onClearSearch: onClearSearch,
                  onRetry: onRetry,
                  onEmptyAction: onEmptyAction,
                  onAppointmentTap: onAppointmentTap,
                  onSecondaryActionTap: onSecondaryActionTap,
                  onPrimaryActionTap: onPrimaryActionTap,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DateAndLanguageHeader extends StatelessWidget {
  const _DateAndLanguageHeader({
    required this.bsDate,
    required this.strings,
    required this.isPrimaryLanguageSelected,
    required this.onLanguageChanged,
    this.adDate,
  });

  final String bsDate;
  final String? adDate;
  final TodayScreenStrings strings;
  final bool isPrimaryLanguageSelected;
  final ValueChanged<bool> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final dateWidget = DualDateText(
      bsDate: bsDate,
      adDate: adDate,
      layout: DualDateLayout.inline,
    );

    final switcher = AppLanguageSwitcher(
      primaryLabel: strings.primaryLanguageLabel,
      secondaryLabel: strings.secondaryLanguageLabel,
      isPrimarySelected: isPrimaryLanguageSelected,
      onChanged: onLanguageChanged,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth < 300 || textScale > 1.2) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              dateWidget,
              const SizedBox(height: AppSpacing.s8),
              Align(alignment: Alignment.centerRight, child: switcher),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(child: dateWidget),
            const SizedBox(width: AppSpacing.s8),
            switcher,
          ],
        );
      },
    );
  }
}
