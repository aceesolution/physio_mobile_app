import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import 'app_badge.dart';

/// Tab descriptor for [AppTabBar].
@immutable
class AppTabItem {
  /// Creates an [AppTabItem].
  const AppTabItem({required this.label, this.icon, this.badgeCount});

  /// Localized tab label.
  final String label;

  /// Optional leading icon.
  final IconData? icon;

  /// Optional count badge displayed beside [label].
  final int? badgeCount;
}

/// Brand-accented tab bar supporting fixed and horizontally scrollable tabs.
class AppTabBar extends StatelessWidget implements PreferredSizeWidget {
  /// Creates an [AppTabBar].
  const AppTabBar({
    required this.items,
    this.controller,
    this.isScrollable = false,
    this.onTap,
    super.key,
  });

  /// Ordered tab descriptors matching the parent [TabController].
  final List<AppTabItem> items;

  /// Optional explicit [TabController]; inherits [DefaultTabController] if null.
  final TabController? controller;

  /// Enables horizontal scrolling for four or more tabs.
  final bool isScrollable;

  /// Optional callback invoked with the tapped tab index.
  final ValueChanged<int>? onTap;

  @override
  Size get preferredSize => const Size.fromHeight(AppSpacing.minTouchTarget);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: TabBar(
        controller: controller,
        isScrollable: isScrollable,
        tabAlignment: isScrollable ? TabAlignment.start : TabAlignment.fill,
        onTap: onTap,
        indicatorColor: colors.brandPrimary,
        indicatorWeight: 2.5,
        labelColor: colors.brandPrimary,
        unselectedLabelColor: colors.textSecondary,
        dividerColor: colors.surface.withValues(alpha: 0.0),
        tabs: items.map((item) {
          return Tab(
            height: AppSpacing.minTouchTarget,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (item.icon != null) ...<Widget>[
                  Icon(item.icon, size: AppSpacing.iconSm),
                  const SizedBox(width: AppSpacing.s4),
                ],
                Flexible(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (item.badgeCount != null &&
                    item.badgeCount! > 0) ...<Widget>[
                  const SizedBox(width: AppSpacing.s4),
                  AppBadge(count: item.badgeCount!, tone: StatusTone.info),
                ],
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
