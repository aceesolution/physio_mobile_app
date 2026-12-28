import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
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

/// Centered circular quick-action button embedded inside [AppBottomNavBar].
@immutable
class AppBottomNavCenterAction {
  /// Creates an [AppBottomNavCenterAction].
  const AppBottomNavCenterAction({
    required this.onTap,
    required this.semanticLabel,
    this.icon = Icons.add_rounded,
    this.tooltip,
  });

  /// Callback invoked when the center button is tapped.
  final VoidCallback? onTap;

  /// Localized screen-reader label.
  final String semanticLabel;

  /// Icon glyph (defaults to `+`).
  final IconData icon;

  /// Optional localized tooltip.
  final String? tooltip;
}

/// 64 dp portrait bottom navigation bar with brand-colored active state,
/// optional 10% brand tint icon indicator, per-item count badges, and an
/// optional centered circular quick-action button.
class AppBottomNavBar extends StatelessWidget {
  /// Creates an [AppBottomNavBar].
  const AppBottomNavBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.centerAction,
    this.showActiveIndicator = true,
    super.key,
  }) : assert(items.length >= 2, 'At least 2 nav items are required');

  /// Ordered destinations (4 items flanking [centerAction], or 5 standard).
  final List<AppBottomNavItem> items;

  /// Index of the currently active destination.
  final int currentIndex;

  /// Called with the tapped destination index.
  final ValueChanged<int> onTap;

  /// Optional centered 48x48 circular brand action inserted midway.
  final AppBottomNavCenterAction? centerAction;

  /// Shows the 10% brand-tinted pill behind the active icon when true.
  final bool showActiveIndicator;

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
          child: Row(children: _buildRowChildren(colors, textTheme)),
        ),
      ),
    );
  }

  List<Widget> _buildRowChildren(
    AppColorsExtension colors,
    TextTheme textTheme,
  ) {
    final children = <Widget>[];
    final centerIndex = centerAction != null ? items.length ~/ 2 : -1;

    for (var index = 0; index < items.length; index++) {
      if (index == centerIndex && centerAction != null) {
        children.add(_buildCenterButton(colors, centerAction!));
      }
      children.add(_buildNavItem(colors, textTheme, items[index], index));
    }
    return children;
  }

  Widget _buildCenterButton(
    AppColorsExtension colors,
    AppBottomNavCenterAction action,
  ) {
    return _CenterActionButton(colors: colors, action: action);
  }

  Widget _buildNavItem(
    AppColorsExtension colors,
    TextTheme textTheme,
    AppBottomNavItem item,
    int index,
  ) {
    final isSelected = index == currentIndex;
    final fgColor = isSelected ? colors.brandPrimary : colors.textSecondary;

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
                        curve: Curves.easeOutCubic,
                        padding: showActiveIndicator
                            ? const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s12,
                                vertical: AppSpacing.s4,
                              )
                            : const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: showActiveIndicator && isSelected
                              ? colors.brandSelectedTint
                              : colors.surface.withValues(alpha: 0.0),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusPill,
                          ),
                        ),
                        child: AnimatedScale(
                          scale: isSelected ? 1.06 : 1.0,
                          duration: const Duration(milliseconds: 160),
                          curve: Curves.easeOutCubic,
                          child: Icon(
                            isSelected ? item.selectedIcon : item.icon,
                            size: AppSpacing.iconLg,
                            color: fgColor,
                          ),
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
                    style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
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
  }
}

class _CenterActionButton extends StatefulWidget {
  const _CenterActionButton({required this.colors, required this.action});

  final AppColorsExtension colors;
  final AppBottomNavCenterAction action;

  @override
  State<_CenterActionButton> createState() => _CenterActionButtonState();
}

class _CenterActionButtonState extends State<_CenterActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final action = widget.action;
    final isEnabled = action.onTap != null;

    final button = Semantics(
      button: true,
      enabled: isEnabled,
      label: action.semanticLabel,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
        child: AnimatedScale(
          scale: _isPressed && isEnabled ? 0.92 : 1.0,
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOutCubic,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: isEnabled ? AppElevation.level2 : AppElevation.level0,
            ),
            child: Material(
              color: isEnabled ? colors.brandPrimary : colors.border,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: action.onTap,
                onHighlightChanged: (value) {
                  if (_isPressed != value) {
                    setState(() => _isPressed = value);
                  }
                },
                customBorder: const CircleBorder(),
                splashColor: colors.onBrand.withValues(alpha: 0.16),
                child: SizedBox(
                  width: AppSpacing.minTouchTarget,
                  height: AppSpacing.minTouchTarget,
                  child: Icon(
                    action.icon,
                    size: AppSpacing.iconLg,
                    color: isEnabled ? colors.onBrand : colors.textSubtle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (action.tooltip == null) return button;
    return Tooltip(message: action.tooltip, child: button);
  }
}
