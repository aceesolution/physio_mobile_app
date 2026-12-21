import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../data/today_view_models.dart';
import 'today_appointment_card.dart';
import 'today_doctor_queue_header.dart';

/// Queue & Appointments section combining heading, debounced search, status
/// filter chips, and clinician-grouped appointment cards (plus empty/error).
class TodayQueueSection extends StatelessWidget {
  /// Creates a [TodayQueueSection].
  const TodayQueueSection({
    required this.strings,
    required this.filterOptions,
    required this.selectedFilterId,
    required this.onFilterChanged,
    required this.groups,
    this.searchController,
    this.searchQuery,
    this.isSearchLoading = false,
    this.errorMessage,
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

  /// Localized copy bundle.
  final TodayScreenStrings strings;

  /// Horizontal status filter chip options.
  final List<TodayFilterOption> filterOptions;

  /// Currently selected filter chip id.
  final String selectedFilterId;

  /// Called when a filter chip is tapped.
  final ValueChanged<String> onFilterChanged;

  /// Doctor-grouped appointments to render.
  final List<TodayDoctorQueueGroup> groups;

  /// Optional search controller.
  final TextEditingController? searchController;

  /// Initial/current search text when [searchController] is null.
  final String? searchQuery;

  /// Displays a loading indicator inside the search bar when true.
  final bool isSearchLoading;

  /// Non-null message switches the queue list area to [ErrorView].
  final String? errorMessage;

  /// Debounced search query callback.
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

  /// Called when a card's secondary button is tapped.
  final ValueChanged<TodayQueueItem>? onSecondaryActionTap;

  /// Called when a card's primary button is tapped.
  final ValueChanged<TodayQueueItem>? onPrimaryActionTap;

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
          child: SectionHeader(title: strings.queueSectionTitle),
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
          const SizedBox(height: AppSpacing.s12),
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
        const SizedBox(height: AppSpacing.s16),
        if (errorMessage != null)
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
        else if (groups.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
            ),
            child: EmptyState(
              icon: Icons.event_available_outlined,
              title: strings.emptyTitle,
              message: strings.emptyMessage,
              actionLabel: strings.emptyActionLabel,
              onAction: onEmptyAction,
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List<Widget>.generate(groups.length, (gIndex) {
                final group = groups[gIndex];
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: gIndex < groups.length - 1 ? AppSpacing.s20 : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      TodayDoctorQueueHeader(label: group.headerLabel),
                      ...List<Widget>.generate(group.items.length, (iIndex) {
                        final item = group.items[iIndex];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: iIndex < group.items.length - 1
                                ? AppSpacing.s12
                                : 0,
                          ),
                          child: TodayAppointmentCard(
                            item: item,
                            onTap: onAppointmentTap != null
                                ? () => onAppointmentTap!(item)
                                : null,
                            onSecondaryAction: onSecondaryActionTap != null
                                ? () => onSecondaryActionTap!(item)
                                : null,
                            onPrimaryAction: onPrimaryActionTap != null
                                ? () => onPrimaryActionTap!(item)
                                : null,
                          ),
                        );
                      }),
                    ],
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}
