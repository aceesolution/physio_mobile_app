import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../config/app_system_ui.dart';
import '../display/app_avatar.dart';
import '../display/app_badge.dart';

class AppClinicHeaderBar extends StatelessWidget
    implements PreferredSizeWidget {
  const AppClinicHeaderBar({
    required this.clinicTitle,
    this.branchName,
    this.branchSelectorSemanticLabel,
    this.userName,
    this.userImageUrl,
    this.profileSemanticLabel,
    this.notificationsTooltip,
    this.hasUnreadNotifications = false,
    this.unreadNotificationCount,
    this.onBranchTap,
    this.onNotificationsTap,
    this.onProfileTap,
    super.key,
  });

  final String clinicTitle;
  final String? branchName;
  final String? branchSelectorSemanticLabel;
  final String? userName;
  final String? userImageUrl;
  final String? profileSemanticLabel;
  final String? notificationsTooltip;
  final bool hasUnreadNotifications;
  final int? unreadNotificationCount;
  final VoidCallback? onBranchTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasBranch = branchName != null && branchName!.trim().isNotEmpty;
    final hasUser =
        (userName != null && userName!.trim().isNotEmpty) ||
        (userImageUrl != null && userImageUrl!.trim().isNotEmpty);
    final hasBadgeCount =
        unreadNotificationCount != null && unreadNotificationCount! > 0;

    return AppBar(
      backgroundColor: colors.surface,
      foregroundColor: colors.textPrimary,
      surfaceTintColor: colors.surface.withValues(alpha: 0.0),
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 60,
      automaticallyImplyLeading: false,
      titleSpacing: AppSpacing.pageMargin,
      systemOverlayStyle: AppSystemUi.overlayStyle,
      shape: Border(
        bottom: BorderSide(color: colors.border.withValues(alpha: 0.7)),
      ),
      title: InkWell(
        onTap: onBranchTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  clinicTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (textTheme.headlineSmall ?? const TextStyle())
                      .copyWith(
                        fontSize: 17,
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.3,
                        height: 1.15,
                      ),
                ),
                if (hasBranch) ...<Widget>[
                  const SizedBox(height: 2),
                  Semantics(
                    label: branchSelectorSemanticLabel ?? branchName!,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            branchName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: (textTheme.bodySmall ?? const TextStyle())
                                .copyWith(
                                  color: colors.textSecondaryDate,
                                  fontWeight: FontWeight.w400,
                                  height: 1.15,
                                ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 15,
                          color: colors.textSecondaryDate,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        Tooltip(
          message: notificationsTooltip ?? '',
          child: Semantics(
            button: onNotificationsTap != null,
            label: notificationsTooltip,
            child: InkWell(
              onTap: onNotificationsTap,
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: AppSpacing.minTouchTarget,
                height: AppSpacing.minTouchTarget,
                child: Center(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      Icon(
                        Icons.notifications_none_rounded,
                        size: 23,
                        color: colors.textPrimary,
                      ),
                      if (hasBadgeCount)
                        Positioned(
                          top: -5,
                          right: -6,
                          child: AppBadge(count: unreadNotificationCount!),
                        )
                      else if (hasUnreadNotifications)
                        const Positioned(
                          top: 0,
                          right: 1,
                          child: AppBadge.dot(),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (hasUser)
          Semantics(
            button: onProfileTap != null,
            label: profileSemanticLabel ?? userName ?? '',
            child: InkWell(
              onTap: onProfileTap,
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: AppSpacing.minTouchTarget,
                height: AppSpacing.minTouchTarget,
                child: Center(
                  child: AppAvatar(
                    name: userName ?? '',
                    imageUrl: userImageUrl,
                    size: AppAvatarSize.sm,
                  ),
                ),
              ),
            ),
          ),
      ],
      actionsPadding: const EdgeInsets.only(right: AppSpacing.s8),
    );
  }
}
