import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../display/app_badge.dart';

/// Destination descriptor for [AppBottomNavBar].
@immutable
class AppBottomNavItem {
  /// Creates an [AppBottomNavItem].
  const AppBottomNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badgeCount = 0,
  });

  /// Outlined icon shown when unselected.
  final IconData icon;

  /// Filled/accented icon shown when selected.
  final IconData selectedIcon;

  /// Short localized destination label.
  final String label;

  /// Optional attention count badge shown when greater than zero.
  final int badgeCount;
}

/// 64 dp portrait bottom navigation bar with 10% brand tint active indicator
/// and optional per-item count badges.
class AppBottomNavBar extends StatelessWidget {
  /// Creates an [AppBottomNavBar].
  const AppBottomNavBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    super.key,
  }) : assert(items.length >= 2, 'At least 2 nav items are required');

  /// Ordered destinations (designed for 5-item phone navigation).
  final List<AppBottomNavItem> items;

  /// Index of the currently active destination.
  final int currentIndex;

  /// Called with the tapped destination index.
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.bottomNavHeight,
          ),
          child: Row(
            children: List<Widget>.generate(items.length, (index) {
              final item = items[index];
              final isSelected = index == currentIndex;
              final fgColor = isSelected
                  ? colors.brandPrimary
                  : colors.textSecondary;

              return Expanded(
                child: Semantics(
                  button: true,
                  selected: isSelected,
                  label: item.label,
                  child: InkWell(
                    onTap: () => onTap(index),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSpacing.bottomNavHeight,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: AppSpacing.s8,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Stack(
                              clipBehavior: Clip.none,
                              children: <Widget>[
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.s12,
                                    vertical: AppSpacing.s4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? colors.brandSelectedTint
                                        : colors.surface.withValues(alpha: 0.0),
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusPill,
                                    ),
                                  ),
                                  child: Icon(
                                    isSelected ? item.selectedIcon : item.icon,
                                    size: AppSpacing.iconLg,
                                    color: fgColor,
                                  ),
                                ),
                                if (item.badgeCount > 0)
                                  Positioned(
                                    right: 2,
                                    top: -4,
                                    child: AppBadge(count: item.badgeCount),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: (textTheme.labelSmall ?? const TextStyle())
                                  .copyWith(
                                    color: fgColor,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
