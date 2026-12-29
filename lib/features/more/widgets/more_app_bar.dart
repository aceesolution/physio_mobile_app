import 'package:flutter/material.dart';

import '../../../core/widgets/widgets.dart';
import '../data/more_view_models.dart';

class MoreAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MoreAppBar({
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

  final MoreScreenStrings strings;
  final String branchName;
  final String userName;
  final String? userImageUrl;
  final bool hasUnreadNotifications;
  final int? unreadNotificationCount;
  final VoidCallback? onBranchTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    return AppClinicHeaderBar(
      clinicTitle: strings.clinicTitle,
      branchName: branchName,
      branchSelectorSemanticLabel: strings.branchSelectorSemanticLabel,
      userName: userName,
      userImageUrl: userImageUrl,
      profileSemanticLabel: strings.profileSemanticLabel,
      notificationsTooltip: strings.notificationsTooltip,
      hasUnreadNotifications: hasUnreadNotifications,
      unreadNotificationCount: unreadNotificationCount,
      onBranchTap: onBranchTap,
      onNotificationsTap: onNotificationsTap,
      onProfileTap: onProfileTap,
    );
  }
}
