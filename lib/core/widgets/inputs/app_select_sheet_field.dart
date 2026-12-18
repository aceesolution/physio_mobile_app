import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../dialogs/app_picker_sheet.dart';

/// Read-only tap-to-open selector field that opens an [AppPickerSheet] with
/// optional search for long single-select lists (e.g. choosing a doctor).
class AppSelectSheetField<T> extends StatelessWidget {
  /// Creates an [AppSelectSheetField].
  const AppSelectSheetField({
    required this.options,
    required this.sheetTitle,
    required this.onChanged,
    this.value,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.searchHint,
    this.emptySearchMessage,
    this.isRequired = false,
    this.enabled = true,
    this.searchable = true,
    this.leadingIcon,
    super.key,
  });

  /// Selectable options rendered inside the modal sheet.
  final List<AppPickerOption<T>> options;

  /// Title shown at the top of the modal picker sheet.
  final String sheetTitle;

  /// Currently selected value, or `null` when empty.
  final T? value;

  /// Called with the selected option value.
  final ValueChanged<T?> onChanged;

  /// Static label above the field.
  final String? label;

  /// Placeholder text displayed when no item is selected.
  final String? hintText;

  /// Supporting text beneath the field.
  final String? helperText;

  /// External clinical error message.
  final String? errorText;

  /// Placeholder inside the sheet's search field when [searchable] is true.
  final String? searchHint;

  /// Message shown inside the sheet when search matches zero options.
  final String? emptySearchMessage;

  /// Marks the field required with an asterisk.
  final bool isRequired;

  /// Enables opening the picker sheet when true.
  final bool enabled;

  /// Displays a search bar at the top of the picker sheet when true.
  final bool searchable;

  /// Optional leading icon inside the field.
  final Widget? leadingIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasError = errorText != null && errorText!.isNotEmpty;

    AppPickerOption<T>? selectedOption;
    for (final option in options) {
      if (option.value == value) {
        selectedOption = option;
        break;
      }
    }

    final labelStyle = (textTheme.labelLarge ?? const TextStyle()).copyWith(
      color: enabled ? colors.textPrimary : colors.textSubtle,
    );
    final valueStyle = (textTheme.bodyLarge ?? const TextStyle()).copyWith(
      fontSize: 16,
      color: selectedOption != null
          ? (enabled ? colors.textPrimary : colors.textSubtle)
          : colors.textSubtle,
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
        Semantics(
          button: true,
          enabled: enabled,
          label: label ?? sheetTitle,
          value: selectedOption?.label,
          child: Material(
            color: enabled ? colors.surface : colors.hoverSecondary,
            borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
            child: InkWell(
              onTap: enabled ? () => _openSheet(context) : null,
              borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSpacing.inputHeight,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s12,
                    vertical: AppSpacing.s12,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusControl,
                    ),
                    border: Border.all(
                      color: hasError
                          ? colors.danger.text
                          : (enabled ? colors.inputBorder : colors.border),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      if (leadingIcon != null) ...<Widget>[
                        leadingIcon!,
                        const SizedBox(width: AppSpacing.s8),
                      ],
                      Expanded(
                        child: Text(
                          selectedOption?.label ?? hintText ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: valueStyle,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: AppSpacing.iconMd,
                        color: enabled
                            ? colors.textSecondary
                            : colors.textSubtle,
                      ),
                    ],
                  ),
                ),
              ),
            ),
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
        ] else if (helperText != null) ...<Widget>[
          const SizedBox(height: AppSpacing.s4),
          Text(
            helperText!,
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _openSheet(BuildContext context) async {
    final result = await AppPickerSheet.show<T>(
      context,
      title: sheetTitle,
      options: options,
      selectedValue: value,
      searchable: searchable,
      searchHint: searchHint,
      emptyMessage: emptySearchMessage,
    );
    if (result != null) {
      onChanged(result);
    }
  }
}
