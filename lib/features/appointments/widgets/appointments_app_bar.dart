import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../data/appointments_view_models.dart';

/// Top [AppAppBar] for the Appointments screen with tappable branch selector,
/// notification bell dot, and staff profile avatar.
class AppointmentsAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  /// Creates an [AppointmentsAppBar].
  const AppointmentsAppBar({
    required this.strings,
    required this.branchName,
    required this.userName,
    this.userImageUrl,
    this.hasUnreadNotifications = false,
    this.unreadNotificationCount,
    this.onBranchTap,
    this.onNotificationsTap,
    this.onProfileTap,
    super.key,
  });

  /// Localized copy bundle.
  final AppointmentsScreenStrings strings;

  /// Active branch name displayed below the clinic title.
  final String branchName;

  /// Logged-in staff member name for avatar initials.
  final String userName;

  /// Optional remote profile image URL.
  final String? userImageUrl;

  /// Shows a compact unread dot on the bell when true and count is unset.
  final bool hasUnreadNotifications;

  /// Optional numeric unread count on the bell.
  final int? unreadNotificationCount;

  /// Called when the clinic/branch title block is tapped.
  final VoidCallback? onBranchTap;

  /// Called when the notification bell button is tapped.
  final VoidCallback? onNotificationsTap;

  /// Called when the profile avatar button is tapped.
  final VoidCallback? onProfileTap;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AppAppBar(
      title: strings.clinicTitle,
      automaticallyImplyLeading: false,
      toolbarHeight: 64,
      onTitleTap: onBranchTap,
      subtitleWidget: Semantics(
        label: strings.branchSelectorSemanticLabel ?? branchName,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.location_on_outlined,
              size: 14,
              color: colors.brandPrimary,
            ),
            const SizedBox(width: AppSpacing.s4),
            Flexible(
              child: Text(
                branchName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: AppSpacing.iconSm,
              color: colors.textSecondary,
            ),
          ],
        ),
      ),
      actions: <Widget>[
        AppIconButton(
          icon: Icons.notifications_none_rounded,
          tooltip: strings.notificationsTooltip,
          badgeCount: unreadNotificationCount,
          showDot: hasUnreadNotifications,
          onPressed: onNotificationsTap,
        ),
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.s8),
          child: Semantics(
            button: onProfileTap != null,
            label: strings.profileSemanticLabel ?? userName,
            child: InkWell(
              onTap: onProfileTap,
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: AppSpacing.minTouchTarget,
                height: AppSpacing.minTouchTarget,
                child: Center(
                  child: AppAvatar(
                    name: userName,
                    imageUrl: userImageUrl,
                    size: AppAvatarSize.sm,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
