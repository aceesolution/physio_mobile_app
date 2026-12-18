import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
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

/// Horizontal segmented selector using a 10% brand tint and brand border on
/// the active option.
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

    return Row(
      children: List<Widget>.generate(options.length, (index) {
        final option = options[index];
        final isSelected = option.value == selectedValue;

        final background = !enabled
            ? colors.hoverSecondary
            : (isSelected ? colors.brandSelectedTint : colors.surface);
        final borderColor = !enabled
            ? colors.border
            : (isSelected ? colors.brandPrimary : colors.inputBorder);
        final foreground = !enabled
            ? colors.textSubtle
            : (isSelected ? colors.brandPrimary : colors.textSecondary);

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index < options.length - 1 ? AppSpacing.s8 : 0,
            ),
            child: Semantics(
              button: true,
              selected: isSelected,
              enabled: enabled,
              label: option.label,
              child: Material(
                color: background,
                borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
                child: InkWell(
                  onTap: enabled ? () => onChanged(option.value) : null,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: AppSpacing.minTouchTarget,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s12,
                      vertical: AppSpacing.s8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusControl,
                      ),
                      border: Border.all(
                        color: borderColor,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        if (option.icon != null) ...<Widget>[
                          Icon(
                            option.icon,
                            size: AppSpacing.iconSm,
                            color: foreground,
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
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
