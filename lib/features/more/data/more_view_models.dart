import 'package:flutter/material.dart';

/// Localized UI copy passed into [MorePage] so zero user-facing strings are
@immutable
class MoreScreenStrings {
  /// Creates a [MoreScreenStrings] bundle.
  const MoreScreenStrings({
    required this.clinicTitle,
    required this.pageTitle,
    required this.emptyTitle,
    required this.errorTitle,
    this.branchSelectorSemanticLabel,
    this.notificationsTooltip,
    this.profileSemanticLabel,
    this.emptyMessage,
    this.emptyActionLabel,
    this.errorMessage,
    this.errorRetryLabel,
  });

  final String clinicTitle;
  final String pageTitle;
  final String emptyTitle;
  final String errorTitle;
  final String? branchSelectorSemanticLabel;
  final String? notificationsTooltip;
  final String? profileSemanticLabel;
  final String? emptyMessage;
  final String? emptyActionLabel;
  final String? errorMessage;
  final String? errorRetryLabel;
}

@immutable
class MoreMenuItem {
  const MoreMenuItem({
    required this.id,
    required this.label,
    required this.icon,
    this.subtitle,
    this.badgeCount = 0,
    this.enabled = true,
    this.isDestructive = false,
  });

  final String id;
  final String label;
  final IconData icon;
  final String? subtitle;
  final int badgeCount;
  final bool enabled;
  final bool isDestructive;
}

@immutable
class MoreMenuGroup {
  const MoreMenuGroup({
    required this.id,
    required this.title,
    required this.items,
  });

  final String id;
  final String title;
  final List<MoreMenuItem> items;
}
