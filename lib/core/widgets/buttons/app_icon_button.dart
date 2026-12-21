import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../display/app_badge.dart';

/// Visual surface styles for [AppIconButton].
enum AppIconButtonVariant {
  /// Transparent icon button without container fill.
  plain,

  /// Soft 10% brand-tinted surface.
  tonal,

  /// Solid brand primary fill with white icon.
  filled,
}

/// Accessible icon button with a guaranteed 48x48 dp hit target and optional
/// numeric badge count.
class AppIconButton extends StatelessWidget {
  /// Creates an [AppIconButton].
  const AppIconButton({
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.semanticLabel,
    this.badgeCount,
    this.showDot = false,
    this.variant = AppIconButtonVariant.plain,
    this.iconSize = AppSpacing.iconLg,
    this.iconColor,
    super.key,
  });

  /// Icon glyph displayed at the center of the button.
  final IconData icon;

  /// Callback invoked on tap; `null` disables interaction.
  final VoidCallback? onPressed;

  /// Localized tooltip displayed on long press or hover.
  final String? tooltip;

  /// Localized accessibility label; falls back to [tooltip].
  final String? semanticLabel;

  /// Optional count badge shown when greater than zero.
  final int? badgeCount;

  /// Displays a compact indicator dot when true and [badgeCount] is unset.
  final bool showDot;

  /// Surface style variant.
  final AppIconButtonVariant variant;

  /// Visual size of [icon] (defaults to `24 dp`).
  final double iconSize;

  /// Optional explicit icon foreground color override.
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isEnabled = onPressed != null;

    final Color background = switch (variant) {
      AppIconButtonVariant.plain => colors.surface.withValues(alpha: 0.0),
      AppIconButtonVariant.tonal =>
        isEnabled ? colors.brandPrimarySoft : colors.hoverSecondary,
      AppIconButtonVariant.filled =>
        isEnabled ? colors.brandPrimary : colors.border,
    };

    final Color foreground =
        iconColor ??
        switch (variant) {
          AppIconButtonVariant.plain =>
            isEnabled ? colors.textSecondary : colors.textSubtle,
          AppIconButtonVariant.tonal =>
            isEnabled ? colors.brandPrimary : colors.textSubtle,
          AppIconButtonVariant.filled =>
            isEnabled ? colors.onBrand : colors.textSubtle,
        };

    final button = IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      iconSize: iconSize,
      constraints: const BoxConstraints(
        minWidth: AppSpacing.minTouchTarget,
        minHeight: AppSpacing.minTouchTarget,
      ),
      style: IconButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        ),
      ),
      icon: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Icon(icon, size: iconSize, color: foreground),
          if (badgeCount != null && badgeCount! > 0)
            Positioned(right: -6, top: -6, child: AppBadge(count: badgeCount!))
          else if (showDot)
            const Positioned(right: 0, top: 0, child: AppBadge.dot()),
        ],
      ),
    );

    final label = semanticLabel ?? tooltip;
    if (label == null) return button;
    return Semantics(
      button: true,
      enabled: isEnabled,
      label: label,
      child: button,
    );
  }
}
