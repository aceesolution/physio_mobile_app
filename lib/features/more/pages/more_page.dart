import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../data/more_view_models.dart';
import '../widgets/more_app_bar.dart';
import '../widgets/more_loading_skeleton.dart';
import '../widgets/more_menu_group_card.dart';

/// Clinic staff More hub screen displaying categorized navigation sections
/// (`Main`, `Clinical`, `Financial`, `Operations`, `Clinic`) with pull-to-refresh,
/// loading skeleton, empty, and error states.
///
/// Designed to live inside the app's bottom-navigation shell (`NavBarHost`) as
/// a pure presentation widget driven by constructor state and callbacks.
class MorePage extends StatelessWidget {
  /// Creates a [MorePage].
  const MorePage({
    required this.strings,
    required this.branchName,
    required this.userName,
    required this.groups,
    required this.onRefresh,
    this.userImageUrl,
    this.hasUnreadNotifications = false,
    this.unreadNotificationCount,
    this.isLoading = false,
    this.errorMessage,
    this.banner,
    this.onBranchTap,
    this.onNotificationsTap,
    this.onProfileTap,
    this.onItemTap,
    this.onRetry,
    this.onEmptyAction,
    super.key,
  });

  /// Localized UI copy bundle.
  final MoreScreenStrings strings;

  /// Active clinic branch display name.
  final String branchName;

  /// Logged-in staff member name used for avatar initials.
  final String userName;

  /// Optional remote staff avatar URL.
  final String? userImageUrl;

  /// Shows a compact unread dot on the bell when true and count is unset.
  final bool hasUnreadNotifications;

  /// Optional numeric unread count on the bell.
  final int? unreadNotificationCount;

  /// Categorized menu sections rendered vertically.
  final List<MoreMenuGroup> groups;

  /// Pull-to-refresh async callback.
  final RefreshCallback onRefresh;

  /// Displays [MoreLoadingSkeleton] when true.
  final bool isLoading;

  /// Non-null message switches the body to [ErrorView].
  final String? errorMessage;

  /// Optional inline status banner rendered directly below the app bar.
  final Widget? banner;

  /// Called when the clinic/branch selector in the app bar is tapped.
  final VoidCallback? onBranchTap;

  /// Called when the notification bell button is tapped.
  final VoidCallback? onNotificationsTap;

  /// Called when the staff avatar button is tapped.
  final VoidCallback? onProfileTap;

  /// Called when a menu row is tapped.
  final ValueChanged<MoreMenuItem>? onItemTap;

  /// Retry callback passed to [ErrorView].
  final VoidCallback? onRetry;

  /// Optional CTA callback passed to [EmptyState].
  final VoidCallback? onEmptyAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final visibleGroups = groups.where((g) => g.items.isNotEmpty).toList();

    return AppScaffold(
      usePagePadding: false,
      banner: banner,
      appBar: MoreAppBar(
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
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.s16,
            AppSpacing.pageMargin,
            AppSpacing.s24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SectionHeader(title: strings.pageTitle),
              const SizedBox(height: AppSpacing.s16),
              if (isLoading)
                const MoreLoadingSkeleton()
              else if (errorMessage != null)
                ErrorView(
                  title: strings.errorTitle,
                  message: errorMessage,
                  retryLabel: strings.errorRetryLabel,
                  onRetry: onRetry,
                )
              else if (visibleGroups.isEmpty)
                EmptyState(
                  icon: Icons.grid_view_outlined,
                  title: strings.emptyTitle,
                  message: strings.emptyMessage,
                  actionLabel: strings.emptyActionLabel,
                  onAction: onEmptyAction,
                )
              else
                ...List<Widget>.generate(visibleGroups.length, (index) {
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index < visibleGroups.length - 1
                          ? AppSpacing.s20
                          : 0,
                    ),
                    child: MoreMenuGroupCard(
                      group: visibleGroups[index],
                      onItemTap: onItemTap,
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}
