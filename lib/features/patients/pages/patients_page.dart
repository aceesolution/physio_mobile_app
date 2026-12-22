import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../data/patients_view_models.dart';
import '../widgets/patient_list_card.dart';
import '../widgets/patients_app_bar.dart';
import '../widgets/patients_loading_skeleton.dart';

/// Clinic staff Patients directory screen featuring the clinic branch app bar,
/// debounced search, status filter chips, and paginated patient cards.
///
/// Designed to live inside the app's bottom-navigation shell (`NavBarHost`) as
/// a pure presentation widget driven by constructor state and callbacks.
class PatientsPage extends StatelessWidget {
  /// Creates a [PatientsPage].
  const PatientsPage({
    required this.strings,
    required this.branchName,
    required this.userName,
    required this.filterOptions,
    required this.selectedFilterId,
    required this.onFilterChanged,
    required this.patients,
    required this.onRefresh,
    this.userImageUrl,
    this.hasUnreadNotifications = false,
    this.unreadNotificationCount,
    this.searchController,
    this.searchQuery,
    this.isSearchLoading = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.banner,
    this.onBranchTap,
    this.onNotificationsTap,
    this.onProfileTap,
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.onClearSearch,
    this.onLoadMore,
    this.onRetry,
    this.onEmptyAction,
    this.onPatientTap,
    super.key,
  });

  /// Localized UI copy bundle.
  final PatientsScreenStrings strings;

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

  /// Horizontal status filter chip options.
  final List<PatientFilterOption> filterOptions;

  /// Currently selected filter chip [PatientFilterOption.id].
  final String selectedFilterId;

  /// Called when the user selects a filter chip.
  final ValueChanged<String> onFilterChanged;

  /// Patient records to display.
  final List<PatientListItem> patients;

  /// Pull-to-refresh async callback.
  final RefreshCallback onRefresh;

  /// Optional search input controller.
  final TextEditingController? searchController;

  /// Initial/current search text when [searchController] is null.
  final String? searchQuery;

  /// Shows a compact loading indicator inside the search field.
  final bool isSearchLoading;

  /// Displays [PatientsLoadingSkeleton] when true and [patients] is empty.
  final bool isLoading;

  /// Shows a loading footer spinner when paginating.
  final bool isLoadingMore;

  /// Non-null error message triggers [ErrorView] when [patients] is empty.
  final String? errorMessage;

  /// Optional inline status banner rendered directly below the app bar.
  final Widget? banner;

  /// Called when the clinic/branch selector in the app bar is tapped.
  final VoidCallback? onBranchTap;

  /// Called when the notification bell button is tapped.
  final VoidCallback? onNotificationsTap;

  /// Called when the staff avatar button is tapped.
  final VoidCallback? onProfileTap;

  /// Debounced search callback.
  final ValueChanged<String>? onSearchChanged;

  /// Immediate search submit callback.
  final ValueChanged<String>? onSearchSubmitted;

  /// Clear search callback.
  final VoidCallback? onClearSearch;

  /// Called when scrolling near the end of the list to fetch the next page.
  final VoidCallback? onLoadMore;

  /// Retry callback passed to [ErrorView].
  final VoidCallback? onRetry;

  /// Optional CTA callback passed to [EmptyState].
  final VoidCallback? onEmptyAction;

  /// Called when a patient card is tapped.
  final ValueChanged<PatientListItem>? onPatientTap;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      usePagePadding: false,
      banner: banner,
      appBar: PatientsAppBar(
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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: AppSpacing.s16),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
            ),
            child: SectionHeader(title: strings.pageTitle),
          ),
          const SizedBox(height: AppSpacing.s12),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
            ),
            child: AppSearchField(
              controller: searchController,
              initialValue: searchQuery,
              hintText: strings.searchHint,
              clearTooltip: strings.clearSearchTooltip,
              isLoading: isSearchLoading,
              onChanged: onSearchChanged,
              onSubmitted: onSearchSubmitted,
              onClear: onClearSearch,
            ),
          ),
          if (filterOptions.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.s8),
            AppChipGroup<String>.single(
              layout: AppChipGroupLayout.horizontalScroll,
              horizontalPadding: AppSpacing.pageMargin,
              selectedValue: selectedFilterId,
              onChanged: onFilterChanged,
              options: filterOptions
                  .map(
                    (option) => AppChipOption<String>(
                      value: option.id,
                      label: option.label,
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: AppSpacing.s8),
          Expanded(
            child: AppRefreshList(
              itemCount: patients.length,
              onRefresh: onRefresh,
              isLoading: isLoading,
              isLoadingMore: isLoadingMore,
              onLoadMore: onLoadMore,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.s8,
                AppSpacing.pageMargin,
                AppSpacing.s24,
              ),
              loadingWidget: const PatientsLoadingSkeleton(),
              errorWidget: errorMessage != null
                  ? ErrorView(
                      title: strings.errorTitle,
                      message: errorMessage,
                      retryLabel: strings.errorRetryLabel,
                      onRetry: onRetry,
                    )
                  : null,
              emptyWidget: EmptyState(
                icon: Icons.people_outline_rounded,
                title: strings.emptyTitle,
                message: strings.emptyMessage,
                actionLabel: strings.emptyActionLabel,
                onAction: onEmptyAction,
              ),
              itemBuilder: (context, index) {
                final patient = patients[index];
                return PatientListCard(
                  item: patient,
                  onTap: onPatientTap != null
                      ? () => onPatientTap!(patient)
                      : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
