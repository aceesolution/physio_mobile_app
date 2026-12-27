import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../widgets/patients_app_bar.dart';
import '../widgets/patients_loading_skeleton.dart';

class PatientsPage extends StatelessWidget {
  const PatientsPage({
    required this.onRefresh,
    this.clinicTitle = 'CTC Physiotherapy',
    this.pageTitle = 'Patients',
    this.searchHint = 'Search name, ID, or phone...',
    this.emptyTitle = 'No patients',
    this.emptyMessage = 'Patients will appear here once loaded.',
    this.emptyActionLabel,
    this.errorTitle = 'Could not load patients',
    this.errorRetryLabel = 'Retry',
    this.branchSelectorSemanticLabel,
    this.notificationsTooltip = 'Notifications',
    this.profileSemanticLabel,
    this.clearSearchTooltip = 'Clear search',
    this.branchName,
    this.userName,
    this.userImageUrl,
    this.hasUnreadNotifications = false,
    this.unreadNotificationCount,
    this.filterOptions = const <AppChipOption<String>>[],
    this.selectedFilterId,
    this.onFilterChanged,
    this.patientCards = const <Widget>[],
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
    super.key,
  });

  final String clinicTitle;
  final String pageTitle;
  final String searchHint;
  final String emptyTitle;
  final String? emptyMessage;
  final String? emptyActionLabel;
  final String errorTitle;
  final String? errorRetryLabel;
  final String? branchSelectorSemanticLabel;
  final String? notificationsTooltip;
  final String? profileSemanticLabel;
  final String? clearSearchTooltip;
  final String? branchName;
  final String? userName;
  final String? userImageUrl;
  final bool hasUnreadNotifications;
  final int? unreadNotificationCount;
  final List<AppChipOption<String>> filterOptions;
  final String? selectedFilterId;
  final ValueChanged<String>? onFilterChanged;
  final List<Widget> patientCards;
  final RefreshCallback onRefresh;
  final TextEditingController? searchController;
  final String? searchQuery;
  final bool isSearchLoading;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;
  final Widget? banner;
  final VoidCallback? onBranchTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSearchSubmitted;
  final VoidCallback? onClearSearch;
  final VoidCallback? onLoadMore;
  final VoidCallback? onRetry;
  final VoidCallback? onEmptyAction;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      usePagePadding: false,
      banner: banner,
      appBar: PatientsAppBar(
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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: AppSpacing.s16),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
            ),
            child: SectionHeader(title: pageTitle),
          ),
          const SizedBox(height: AppSpacing.s12),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
            ),
            child: AppSearchField(
              controller: searchController,
              initialValue: searchQuery,
              hintText: searchHint,
              clearTooltip: clearSearchTooltip,
              isLoading: isSearchLoading,
              onChanged: onSearchChanged,
              onSubmitted: onSearchSubmitted,
              onClear: onClearSearch,
            ),
          ),
          if (filterOptions.isNotEmpty &&
              selectedFilterId != null &&
              onFilterChanged != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s8),
            AppChipGroup<String>.single(
              layout: AppChipGroupLayout.horizontalScroll,
              horizontalPadding: AppSpacing.pageMargin,
              selectedValue: selectedFilterId!,
              onChanged: onFilterChanged!,
              options: filterOptions,
            ),
          ],
          const SizedBox(height: AppSpacing.s8),
          Expanded(
            child: AppRefreshList(
              itemCount: patientCards.length,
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
                      title: errorTitle,
                      message: errorMessage,
                      retryLabel: errorRetryLabel,
                      onRetry: onRetry,
                    )
                  : null,
              emptyWidget: EmptyState(
                icon: Icons.people_outline_rounded,
                title: emptyTitle,
                message: emptyMessage,
                actionLabel: emptyActionLabel,
                onAction: onEmptyAction,
              ),
              itemBuilder: (context, index) => patientCards[index],
            ),
          ),
        ],
      ),
    );
  }
}
