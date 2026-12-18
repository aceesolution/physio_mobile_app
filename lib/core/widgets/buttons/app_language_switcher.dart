import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';

/// Compact two-option segmented language switcher (e.g. `"EN"` / `"नेपाली"`).
///
/// Labels are passed by the caller so no strings are hard-coded.
class AppLanguageSwitcher extends StatelessWidget {
  /// Creates an [AppLanguageSwitcher].
  const AppLanguageSwitcher({
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.isPrimarySelected,
    required this.onChanged,
    this.enabled = true,
    this.semanticLabel,
    super.key,
  });

  /// Label for the primary (left) option.
  final String primaryLabel;

  /// Label for the secondary (right) option.
  final String secondaryLabel;

  /// Whether [primaryLabel] is currently active.
  final bool isPrimarySelected;

  /// Called with `true` when [primaryLabel] is selected, `false` otherwise.
  final ValueChanged<bool> onChanged;

  /// Disables toggling when false.
  final bool enabled;

  /// Optional screen-reader label for the control.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Semantics(
      label: semanticLabel,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: colors.hoverGhost,
          borderRadius: BorderRadius.circular(AppSpacing.radiusBadge),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _OptionPill(
              label: primaryLabel,
              selected: isPrimarySelected,
              enabled: enabled,
              onTap: enabled ? () => onChanged(true) : null,
            ),
            const SizedBox(width: 2),
            _OptionPill(
              label: secondaryLabel,
              selected: !isPrimarySelected,
              enabled: enabled,
              onTap: enabled ? () => onChanged(false) : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionPill extends StatelessWidget {
  const _OptionPill({
    required this.label,
    required this.selected,
    required this.enabled,
    this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSpacing.minTouchTarget,
          minWidth: AppSpacing.minTouchTarget,
        ),
        child: Center(
          widthFactor: 1.0,
          heightFactor: 1.0,
          child: Material(
            color: colors.surface.withValues(alpha: 0.0),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppSpacing.radiusBadge - 2),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s12,
                  vertical: AppSpacing.s4,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? colors.surface
                      : colors.surface.withValues(alpha: 0.0),
                  borderRadius: BorderRadius.circular(
                    AppSpacing.radiusBadge - 2,
                  ),
                  border: Border.all(
                    color: selected
                        ? colors.brandPrimary
                        : colors.surface.withValues(alpha: 0.0),
                  ),
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (textTheme.labelMedium ?? const TextStyle()).copyWith(
                    color: !enabled
                        ? colors.textSubtle
                        : (selected
                              ? colors.brandPrimary
                              : colors.textSecondary),
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
