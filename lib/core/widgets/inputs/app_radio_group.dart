import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';

/// Option item displayed inside [AppRadioGroup].
@immutable
class AppRadioOption<T> {
  /// Creates an [AppRadioOption].
  const AppRadioOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.enabled = true,
  });

  /// Typed value represented by this radio option.
  final T value;

  /// Localized primary label.
  final String label;

  /// Optional supporting description beneath [label].
  final String? subtitle;

  /// Whether this option can be selected.
  final bool enabled;
}

/// Accessible single-select vertical radio group with 48 dp tappable rows.
class AppRadioGroup<T> extends StatelessWidget {
  /// Creates an [AppRadioGroup].
  const AppRadioGroup({
    required this.options,
    required this.groupValue,
    required this.onChanged,
    this.label,
    this.errorText,
    this.isRequired = false,
    this.enabled = true,
    super.key,
  });

  /// Selectable options rendered vertically.
  final List<AppRadioOption<T>> options;

  /// Currently selected value.
  final T? groupValue;

  /// Called when an option is selected.
  final ValueChanged<T?>? onChanged;

  /// Optional group header label.
  final String? label;

  /// External clinical error message.
  final String? errorText;

  /// Marks the group required with an asterisk when [label] is set.
  final bool isRequired;

  /// Disables all options when false.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasError = errorText != null && errorText!.isNotEmpty;
    final labelStyle = (textTheme.labelLarge ?? const TextStyle()).copyWith(
      color: enabled ? colors.textPrimary : colors.textSubtle,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (label != null) ...<Widget>[
          Text.rich(
            TextSpan(
              text: label,
              style: labelStyle,
              children: isRequired
                  ? <InlineSpan>[
                      TextSpan(
                        text: ' *',
                        style: labelStyle.copyWith(color: colors.danger.text),
                      ),
                    ]
                  : const <InlineSpan>[],
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
        ],
        RadioGroup<T>(
          groupValue: groupValue,
          onChanged: enabled && onChanged != null
              ? (val) => onChanged!(val)
              : (_) {},
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: options.map((option) {
              final canTap = enabled && option.enabled && onChanged != null;
              final isSelected = option.value == groupValue;

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s4),
                child: Semantics(
                  inMutuallyExclusiveGroup: true,
                  checked: isSelected,
                  enabled: canTap,
                  label: option.label,
                  child: Material(
                    color: isSelected && canTap
                        ? colors.brandSelectedTint
                        : colors.surface,
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusControl,
                    ),
                    child: InkWell(
                      onTap: canTap ? () => onChanged!(option.value) : null,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusControl,
                      ),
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
                            color: isSelected && canTap
                                ? colors.brandPrimary
                                : colors.border,
                          ),
                        ),
                        child: Row(
                          children: <Widget>[
                            Radio<T>(
                              value: option.value,
                              enabled: canTap,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                            const SizedBox(width: AppSpacing.s8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    option.label,
                                    style:
                                        (textTheme.bodyMedium ??
                                                const TextStyle())
                                            .copyWith(
                                              color: canTap
                                                  ? colors.textPrimary
                                                  : colors.textSubtle,
                                              fontWeight: isSelected
                                                  ? FontWeight.w500
                                                  : FontWeight.w400,
                                            ),
                                  ),
                                  if (option.subtitle != null) ...<Widget>[
                                    const SizedBox(height: 2),
                                    Text(
                                      option.subtitle!,
                                      style:
                                          (textTheme.bodySmall ??
                                                  const TextStyle())
                                              .copyWith(
                                                color: canTap
                                                    ? colors.textSecondary
                                                    : colors.textSubtle,
                                              ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        if (hasError) ...<Widget>[
          const SizedBox(height: AppSpacing.s4),
          Text(
            errorText!,
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: colors.danger.text,
            ),
          ),
        ],
      ],
    );
  }
}
