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
    this.logoutLabel = 'Log out',
    this.onLogout,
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

  /// Label displayed on the standalone logout card at the bottom of the page.
  final String logoutLabel;

  /// Called when the user taps the standalone logout card.
  final VoidCallback? onLogout;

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
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: isLoading
                    ? const KeyedSubtree(
                        key: ValueKey<String>('loading'),
                        child: MoreLoadingSkeleton(),
                      )
                    : errorMessage != null
                    ? KeyedSubtree(
                        key: const ValueKey<String>('error'),
                        child: ErrorView(
                          title: strings.errorTitle,
                          message: errorMessage,
                          retryLabel: strings.errorRetryLabel,
                          onRetry: onRetry,
                        ),
                      )
                    : visibleGroups.isEmpty
                    ? KeyedSubtree(
                        key: const ValueKey<String>('empty'),
                        child: EmptyState(
                          icon: Icons.grid_view_outlined,
                          title: strings.emptyTitle,
                          message: strings.emptyMessage,
                          actionLabel: strings.emptyActionLabel,
                          onAction: onEmptyAction,
                        ),
                      )
                    : Column(
                        key: const ValueKey<String>('content'),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          ...List<Widget>.generate(visibleGroups.length, (
                            index,
                          ) {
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
                          if (logoutLabel.isNotEmpty) ...<Widget>[
                            const SizedBox(height: AppSpacing.s24),
                            _LogoutCard(label: logoutLabel, onTap: onLogout),
                          ],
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

class _LogoutCard extends StatelessWidget {
  const _LogoutCard({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s12,
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.danger.fill,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.logout_rounded,
                  size: AppSpacing.iconMd,
                  color: colors.danger.text,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (textTheme.titleMedium ?? const TextStyle()).copyWith(
                    color: colors.danger.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
