import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';

/// Option item displayed inside an [AppDropdownField].
@immutable
class AppDropdownOption<T> {
  /// Creates an [AppDropdownOption].
  const AppDropdownOption({
    required this.value,
    required this.label,
    this.leading,
    this.enabled = true,
  });

  /// Underlying typed value.
  final T value;

  /// Localized display label.
  final String label;

  /// Optional leading widget shown in the dropdown menu row.
  final Widget? leading;

  /// Whether this option can be selected.
  final bool enabled;
}

/// Styled dropdown field with a static label above, 52 dp minimum height, and
/// 16 dp text matching [AppTextField].
class AppDropdownField<T> extends StatelessWidget {
  /// Creates an [AppDropdownField].
  const AppDropdownField({
    required this.options,
    required this.onChanged,
    this.value,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.isRequired = false,
    this.enabled = true,
    this.validator,
    super.key,
  });

  /// Available selectable options.
  final List<AppDropdownOption<T>> options;

  /// Currently selected value, or `null` when unselected.
  final T? value;

  /// Called when the user selects an option.
  final ValueChanged<T?>? onChanged;

  /// Static label displayed above the control.
  final String? label;

  /// Placeholder text displayed when [value] is null.
  final String? hintText;

  /// Supporting text beneath the control.
  final String? helperText;

  /// External clinical error message.
  final String? errorText;

  /// Marks the field required with an asterisk.
  final bool isRequired;

  /// Disables opening the menu when false.
  final bool enabled;

  /// Optional validator evaluated when placed inside a [Form].
  final FormFieldValidator<T>? validator;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasError = errorText != null && errorText!.isNotEmpty;
    final labelStyle = (textTheme.labelLarge ?? const TextStyle()).copyWith(
      color: enabled ? colors.textPrimary : colors.textSubtle,
    );
    final valueStyle = (textTheme.bodyLarge ?? const TextStyle()).copyWith(
      fontSize: 16,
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
        FormField<T>(
          key: ValueKey<T?>(value),
          initialValue: value,
          enabled: enabled,
          validator: validator,
          builder: (field) {
            final effectiveError = hasError ? errorText : field.errorText;
            return InputDecorator(
              isEmpty: value == null,
              decoration: InputDecoration(
                hintText: hintText,
                helperText: effectiveError == null ? helperText : null,
                helperMaxLines: 2,
                errorText: effectiveError,
                errorMaxLines: 2,
                fillColor: enabled ? colors.surface : colors.hoverSecondary,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s12,
                  vertical: AppSpacing.s4,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<T>(
                  value: value,
                  isExpanded: true,
                  dropdownColor: colors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: AppSpacing.iconMd,
                    color: enabled ? colors.textSecondary : colors.textSubtle,
                  ),
                  hint: hintText != null
                      ? Text(
                          hintText!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: valueStyle.copyWith(color: colors.textSubtle),
                        )
                      : null,
                  style: valueStyle,
                  items: options.map((option) {
                    return DropdownMenuItem<T>(
                      value: option.value,
                      enabled: option.enabled,
                      child: Row(
                        children: <Widget>[
                          if (option.leading != null) ...<Widget>[
                            option.leading!,
                            const SizedBox(width: AppSpacing.s8),
                          ],
                          Expanded(
                            child: Text(
                              option.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: valueStyle.copyWith(
                                color: option.enabled
                                    ? colors.textPrimary
                                    : colors.textSubtle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: enabled
                      ? (selected) {
                          field.didChange(selected);
                          onChanged?.call(selected);
                        }
                      : null,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
