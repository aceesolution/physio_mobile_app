import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_text_styles.dart';
import '../../utils/input_formatters.dart';
import 'app_text_field.dart';

/// Monetary amount input enforcing decimal digits with tabular figures and an
/// optional static currency prefix (e.g. `"Rs."`).
class AppAmountField extends StatelessWidget {
  /// Creates an [AppAmountField].
  const AppAmountField({
    this.controller,
    this.initialValue,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.currencyPrefix,
    this.maxDecimals = 2,
    this.isRequired = false,
    this.enabled = true,
    this.readOnly = false,
    this.textInputAction = TextInputAction.done,
    this.focusNode,
    this.validator,
    this.autovalidateMode,
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  /// Optional controller.
  final TextEditingController? controller;

  /// Initial amount text when [controller] is omitted.
  final String? initialValue;

  /// Static label rendered above the field.
  final String? label;

  /// Placeholder hint text.
  final String? hintText;

  /// Supporting helper text.
  final String? helperText;

  /// External error message.
  final String? errorText;

  /// Static currency adorner passed by caller (e.g. `"Rs."`).
  final String? currencyPrefix;

  /// Maximum decimal digits allowed (defaults to `2`).
  final int maxDecimals;

  /// Marks the field required with an asterisk.
  final bool isRequired;

  /// Enables editing when true.
  final bool enabled;

  /// Prevents editing when true.
  final bool readOnly;

  /// Keyboard action button.
  final TextInputAction? textInputAction;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Optional form validator.
  final FormFieldValidator<String>? validator;

  /// Auto-validation timing.
  final AutovalidateMode? autovalidateMode;

  /// Value change callback.
  final ValueChanged<String>? onChanged;

  /// Keyboard submit callback.
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final baseStyle =
        Theme.of(context).textTheme.bodyLarge ?? const TextStyle();

    return AppTextField(
      controller: controller,
      initialValue: initialValue,
      label: label,
      hintText: hintText,
      helperText: helperText,
      errorText: errorText,
      prefixText: currencyPrefix,
      isRequired: isRequired,
      enabled: enabled,
      readOnly: readOnly,
      keyboardType: TextInputType.numberWithOptions(decimal: maxDecimals > 0),
      textInputAction: textInputAction,
      inputFormatters: <TextInputFormatter>[
        AppInputFormatters.decimalAmount(maxDecimals: maxDecimals),
      ],
      focusNode: focusNode,
      validator: validator,
      autovalidateMode: autovalidateMode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textStyle: AppTextStyles.tabular(baseStyle),
    );
  }
}
