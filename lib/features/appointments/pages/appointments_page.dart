import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../data/appointments_view_models.dart';
import '../widgets/appointment_list_card.dart';
import '../widgets/appointments_app_bar.dart';
import '../widgets/appointments_day_strip.dart';
import '../widgets/appointments_loading_skeleton.dart';

/// Clinic staff Appointments screen displaying the branch header, dual BS/AD
/// month heading, horizontal day strip, physiotherapist filter sheet, status
/// chips, and paginated appointment cards.
///
/// Designed to live inside the app's bottom-navigation shell (`NavBarHost`) as
/// a pure presentation widget driven by constructor state and callbacks.
class AppointmentsPage extends StatelessWidget {
  /// Creates an [AppointmentsPage].
  const AppointmentsPage({
    required this.strings,
    required this.branchName,
    required this.userName,
    required this.bsMonthYear,
    required this.days,
    required this.selectedDayId,
    required this.onDaySelected,
    required this.physioOptions,
    required this.selectedPhysioId,
    required this.onPhysioChanged,
    required this.filterOptions,
    required this.selectedFilterId,
    required this.onFilterChanged,
    required this.appointments,
    required this.onRefresh,
    this.adMonthYear,
    this.userImageUrl,
    this.hasUnreadNotifications = false,
    this.unreadNotificationCount,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.banner,
    this.onBranchTap,
    this.onNotificationsTap,
    this.onProfileTap,
    this.onLoadMore,
    this.onRetry,
    this.onEmptyAction,
    this.onAppointmentTap,
    this.onSecondaryActionTap,
    this.onPrimaryActionTap,
    super.key,
  });

  /// Localized UI copy bundle.
  final AppointmentsScreenStrings strings;

  /// Active clinic branch display name.
  final String branchName;

  /// Logged-in staff member name used for avatar initials.
  final String userName;

  /// Primary Bikram Sambat month/year label (e.g. `"कार्तिक २०८३"`).
  final String bsMonthYear;

  /// Optional secondary AD month/year label (e.g. `"Nov 2026"`).
  final String? adMonthYear;

  /// Optional remote staff avatar URL.
  final String? userImageUrl;

  /// Shows a compact unread dot on the bell when true and count is unset.
  final bool hasUnreadNotifications;

  /// Optional numeric unread count on the bell.
  final int? unreadNotificationCount;

  /// Day entries displayed in the horizontal dual-date strip.
  final List<AppointmentDayOption> days;

  /// Currently selected [AppointmentDayOption.id].
  final String selectedDayId;

  /// Called when the user selects a day card.
  final ValueChanged<String> onDaySelected;

  /// Physiotherapist filter options displayed inside [AppSelectSheetField].
  final List<AppPickerOption<String>> physioOptions;

  /// Currently selected physiotherapist option value.
  final String? selectedPhysioId;

  /// Called when the user selects a physiotherapist filter.
  final ValueChanged<String?> onPhysioChanged;

  /// Horizontal status filter chip options.
  final List<AppointmentFilterOption> filterOptions;

  /// Currently selected filter chip [AppointmentFilterOption.id].
  final String selectedFilterId;

  /// Called when the user taps a status filter chip.
  final ValueChanged<String> onFilterChanged;

  /// Appointments rendered in the vertical list.
  final List<AppointmentListItem> appointments;

  /// Pull-to-refresh async callback.
  final RefreshCallback onRefresh;

  /// Displays [AppointmentsLoadingSkeleton] when true and list is empty.
  final bool isLoading;

  /// Displays a loading footer spinner while fetching the next page.
  final bool isLoadingMore;

  /// Non-null message switches the list area to [ErrorView] when empty.
  final String? errorMessage;

  /// Optional inline status banner rendered directly below the app bar.
  final Widget? banner;

  /// Called when the clinic/branch selector in the app bar is tapped.
  final VoidCallback? onBranchTap;

  /// Called when the notification bell button is tapped.
  final VoidCallback? onNotificationsTap;

  /// Called when the staff avatar button is tapped.
  final VoidCallback? onProfileTap;

  /// Called when scrolling near the end of the list.
  final VoidCallback? onLoadMore;

  /// Retry callback passed to [ErrorView].
  final VoidCallback? onRetry;

  /// Optional CTA callback passed to [EmptyState].
  final VoidCallback? onEmptyAction;

  /// Called when an appointment card is tapped.
  final ValueChanged<AppointmentListItem>? onAppointmentTap;

  /// Called when a card's secondary action button is tapped.
  final ValueChanged<AppointmentListItem>? onSecondaryActionTap;

  /// Called when a card's primary action button is tapped.
  final ValueChanged<AppointmentListItem>? onPrimaryActionTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return AppScaffold(
      usePagePadding: false,
      banner: banner,
      appBar: AppointmentsAppBar(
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
            child: _TitleAndMonthRow(
              title: strings.pageTitle,
              bsMonthYear: bsMonthYear,
              adMonthYear: adMonthYear,
            ),
          ),
          if (days.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.s12),
            AppointmentsDayStrip(
              days: days,
              selectedDayId: selectedDayId,
              onDaySelected: onDaySelected,
            ),
          ],
          const SizedBox(height: AppSpacing.s12),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
            ),
            child: AppSelectSheetField<String>(
              options: physioOptions,
              value: selectedPhysioId,
              sheetTitle: strings.physioPickerTitle,
              hintText: strings.physioPickerHint,
              searchHint: strings.physioSearchHint,
              emptySearchMessage: strings.physioEmptyMessage,
              onChanged: onPhysioChanged,
              leadingIcon: Icon(
                Icons.medical_services_outlined,
                size: AppSpacing.iconMd,
                color: colors.info.text,
              ),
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
              itemCount: appointments.length,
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
              loadingWidget: const AppointmentsLoadingSkeleton(),
              errorWidget: errorMessage != null
                  ? ErrorView(
                      title: strings.errorTitle,
                      message: errorMessage,
                      retryLabel: strings.errorRetryLabel,
                      onRetry: onRetry,
                    )
                  : null,
              emptyWidget: EmptyState(
                icon: Icons.event_busy_outlined,
                title: strings.emptyTitle,
                message: strings.emptyMessage,
                actionLabel: strings.emptyActionLabel,
                onAction: onEmptyAction,
              ),
              itemBuilder: (context, index) {
                final item = appointments[index];
                return AppointmentListCard(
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TitleAndMonthRow extends StatelessWidget {
  const _TitleAndMonthRow({
    required this.title,
    required this.bsMonthYear,
    this.adMonthYear,
  });

  final String title;
  final String bsMonthYear;
  final String? adMonthYear;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final monthText = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: colors.border),
      ),
      child: DualDateText(
        bsDate: bsMonthYear,
        adDate: adMonthYear,
        layout: DualDateLayout.inline,
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth < 300 || textScale > 1.2) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SectionHeader(title: title),
              const SizedBox(height: 2),
              monthText,
            ],
          );
        }

        return SectionHeader(title: title, trailing: monthText);
      },
    );
  }
}
