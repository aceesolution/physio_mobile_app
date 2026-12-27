import 'package:flutter/material.dart';

import '../../../core/widgets/widgets.dart';

class PatientsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PatientsAppBar({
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
    return AppClinicHeaderBar(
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
    );
  }
}
