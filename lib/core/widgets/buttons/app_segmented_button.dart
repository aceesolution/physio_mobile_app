import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';

/// Option model for [AppSegmentedButton].
@immutable
class AppSegmentOption<T> {
  /// Creates an [AppSegmentOption].
  const AppSegmentOption({required this.value, required this.label, this.icon});

  /// Underlying typed value for this segment.
  final T value;

  /// Localized visible label.
  final String label;

  /// Optional leading icon.
  final IconData? icon;
}

/// Minimal flat track-based segmented selector with an animated active thumb.
class AppSegmentedButton<T> extends StatelessWidget {
  /// Creates an [AppSegmentedButton].
  const AppSegmentedButton({
    required this.options,
    required this.selectedValue,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });

  /// Available choices rendered evenly across the row.
  final List<AppSegmentOption<T>> options;

  /// Currently active option value.
  final T selectedValue;

  /// Called with the tapped option's value.
  final ValueChanged<T> onChanged;

  /// Whether user selection is enabled.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.hoverSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: List<Widget>.generate(options.length, (index) {
          final option = options[index];
          final isSelected = option.value == selectedValue;
          final foreground = !enabled
              ? colors.textSubtle
              : (isSelected ? colors.textPrimary : colors.textSecondary);

          return Expanded(
            child: Semantics(
              button: true,
              selected: isSelected,
              enabled: enabled,
              label: option.label,
              child: Material(
                type: MaterialType.transparency,
                borderRadius: BorderRadius.circular(9),
                child: InkWell(
                  onTap: enabled ? () => onChanged(option.value) : null,
                  borderRadius: BorderRadius.circular(9),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    constraints: const BoxConstraints(
                      minHeight: AppSpacing.compactButtonVisualHeight,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s8,
                      vertical: AppSpacing.s8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (enabled ? colors.surface : colors.hoverGhost)
                          : colors.surface.withValues(alpha: 0.0),
                      borderRadius: BorderRadius.circular(9),
                      border: isSelected && enabled
                          ? Border.all(color: colors.border)
                          : null,
                      boxShadow: isSelected && enabled
                          ? AppElevation.level1
                          : null,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        if (option.icon != null) ...<Widget>[
                          Icon(
                            option.icon,
                            size: AppSpacing.iconSm,
                            color: isSelected && enabled
                                ? colors.brandPrimary
                                : foreground,
                          ),
                          const SizedBox(width: AppSpacing.s4),
                        ],
                        Flexible(
                          child: Text(
                            option.label,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: (textTheme.labelMedium ?? const TextStyle())
                                .copyWith(
                                  color: foreground,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  letterSpacing: -0.1,
                                ),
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
    );
  }
}
