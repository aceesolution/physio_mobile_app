import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';

class TodayQueueSection extends StatelessWidget {
  const TodayQueueSection({
    required this.queueSectionTitle,
    required this.searchHint,
    required this.emptyTitle,
    required this.errorTitle,
    this.clearSearchTooltip,
    this.emptyMessage,
    this.emptyActionLabel,
    this.errorRetryLabel,
    this.filterOptions = const <AppChipOption<String>>[],
    this.selectedFilterId,
    this.onFilterChanged,
    this.queueSections = const <Widget>[],
    this.searchController,
    this.searchQuery,
    this.isSearchLoading = false,
    this.errorMessage,
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.onClearSearch,
    this.onRetry,
    this.onEmptyAction,
    super.key,
  });

  final String queueSectionTitle;
  final String searchHint;
  final String emptyTitle;
  final String errorTitle;
  final String? clearSearchTooltip;
  final String? emptyMessage;
  final String? emptyActionLabel;
  final String? errorRetryLabel;
  final List<AppChipOption<String>> filterOptions;
  final String? selectedFilterId;
  final ValueChanged<String>? onFilterChanged;
  final List<Widget> queueSections;
  final TextEditingController? searchController;
  final String? searchQuery;
  final bool isSearchLoading;
  final String? errorMessage;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSearchSubmitted;
  final VoidCallback? onClearSearch;
  final VoidCallback? onRetry;
  final VoidCallback? onEmptyAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin,
          ),
          child: SectionHeader(title: queueSectionTitle),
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
          const SizedBox(height: AppSpacing.s12),
          AppChipGroup<String>.single(
            layout: AppChipGroupLayout.horizontalScroll,
            horizontalPadding: AppSpacing.pageMargin,
            selectedValue: selectedFilterId!,
            onChanged: onFilterChanged!,
            options: filterOptions,
          ),
        ],
        const SizedBox(height: AppSpacing.s16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: errorMessage != null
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
              : queueSections.isEmpty
              ? Padding(
                  key: const ValueKey<String>('empty'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageMargin,
                  ),
                  child: EmptyState(
                    icon: Icons.event_available_outlined,
                    title: emptyTitle,
                    message: emptyMessage,
                    actionLabel: emptyActionLabel,
                    onAction: onEmptyAction,
                  ),
                )
              : Padding(
                  key: ValueKey<String>(
                    'list-${selectedFilterId ?? 'all'}-${queueSections.length}',
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageMargin,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: List<Widget>.generate(queueSections.length, (
                      index,
                    ) {
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index < queueSections.length - 1
                              ? AppSpacing.s20
                              : 0,
                        ),
                        child: queueSections[index],
                      );
                    }),
                  ),
                ),
        ),
      ],
    );
  }
}
