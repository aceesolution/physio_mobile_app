import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';

/// Extended brand floating action button for primary mobile quick actions.
class AppQuickActionButton extends StatelessWidget {
  /// Creates an [AppQuickActionButton].
  const AppQuickActionButton({
    required this.label,
    required this.icon,
    this.onPressed,
    this.isLoading = false,
    this.tooltip,
    super.key,
  });

  /// Localized action label.
  final String label;

  /// Leading action icon.
  final IconData icon;

  /// Callback invoked on tap; `null` disables the button.
  final VoidCallback? onPressed;

  /// Shows a compact spinner and disables taps while loading.
  final bool isLoading;

  /// Optional localized tooltip.
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isEnabled = onPressed != null && !isLoading;

    final child = Material(
      color: isEnabled ? colors.brandPrimary : colors.border,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: InkWell(
        onTap: isEnabled ? onPressed : null,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        splashColor: colors.onBrand.withValues(alpha: 0.16),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
            minWidth: AppSpacing.minTouchTarget,
            maxWidth: 260,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            boxShadow: isEnabled ? AppElevation.level2 : AppElevation.level0,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (isLoading)
                SizedBox.square(
                  dimension: AppSpacing.iconMd,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(colors.onBrand),
                  ),
                )
              else
                Icon(
                  icon,
                  size: AppSpacing.iconMd,
                  color: isEnabled ? colors.onBrand : colors.textSubtle,
                ),
              const SizedBox(width: AppSpacing.s8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (textTheme.labelLarge ?? const TextStyle()).copyWith(
                    color: isEnabled ? colors.onBrand : colors.textSubtle,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final wrapped = tooltip != null
        ? Tooltip(message: tooltip, child: child)
        : child;
    return Semantics(
      button: true,
      enabled: isEnabled,
      label: label,
      child: wrapped,
    );
  }
}
