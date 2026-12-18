import 'package:flutter/material.dart';

import '../../../app/theme/app_text_styles.dart';
import '../../utils/input_formatters.dart';
import 'app_text_field.dart';

/// Nepali mobile number input allowing up to 10 digits with an optional
/// static prefix (e.g. `"+977"`).
class AppPhoneField extends StatelessWidget {
  /// Creates an [AppPhoneField].
  const AppPhoneField({
    this.controller,
    this.initialValue,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixText,
    this.isRequired = false,
    this.enabled = true,
    this.readOnly = false,
    this.textInputAction = TextInputAction.next,
    this.focusNode,
    this.validator,
    this.autovalidateMode,
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  /// Optional controller.
  final TextEditingController? controller;

  /// Initial digits when [controller] is omitted.
  final String? initialValue;

  /// Static label rendered above the field.
  final String? label;

  /// Placeholder text.
  final String? hintText;

  /// Supporting helper text.
  final String? helperText;

  /// External error message.
  final String? errorText;

  /// Optional static prefix displayed before the number (e.g. `"+977"`).
  final String? prefixText;

  /// Marks the field required with an asterisk.
  final bool isRequired;

  /// Enables editing when true.
  final bool enabled;

  /// Prevents editing when true.
  final bool readOnly;

  /// Soft keyboard action button.
  final TextInputAction? textInputAction;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Optional form validator.
  final FormFieldValidator<String>? validator;

  /// Auto-validation mode.
  final AutovalidateMode? autovalidateMode;

  /// Value change callback.
  final ValueChanged<String>? onChanged;

  /// Submit callback.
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
      prefixText: prefixText,
      isRequired: isRequired,
      enabled: enabled,
      readOnly: readOnly,
      keyboardType: TextInputType.phone,
      textInputAction: textInputAction,
      inputFormatters: AppInputFormatters.phone(),
      autofillHints: const <String>[AutofillHints.telephoneNumberNational],
      focusNode: focusNode,
      validator: validator,
      autovalidateMode: autovalidateMode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textStyle: AppTextStyles.tabular(baseStyle),
    );
  }
}
